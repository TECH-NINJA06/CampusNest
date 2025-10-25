package controllers

import (
	"backend/models"
	"backend/services"
	"context"
	"net/http"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
)

// JobController holds the collections needed for job-related operations and service layer
type JobController struct {
	JobCollection         *mongo.Collection
	UserCollection        *mongo.Collection
	ApplicationCollection *mongo.Collection

	// Service layer for microservice architecture preparation
	jobService     services.JobService
	userService    services.UserService
	studentService services.StudentService
}

// NewJobController creates a new JobController with service dependencies
func NewJobController(db *mongo.Database) *JobController {
	return &JobController{
		JobCollection:         db.Collection("jobs"),
		UserCollection:        db.Collection("users"),
		ApplicationCollection: db.Collection("applications"),

		// Initialize services for future microservice architecture
		jobService:     services.NewJobService(db),
		userService:    services.NewUserService(db),
		studentService: services.NewStudentService(db),
	}
}

// getStudentAvailableJobs fetches jobs for students with smart filtering.
func (jc *JobController) GetAvailableJobs(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	// Get student ID from context
	userIDHex, _ := c.Get("userID")
	studentID, _ := primitive.ObjectIDFromHex(userIDHex.(string))

	// Fetch all job IDs the student has already applied to
	appliedJobsCursor, err := jc.ApplicationCollection.Find(ctx, bson.M{"student_id": studentID})
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to fetch applied jobs"})
		return
	}
	var appliedJobs []struct {
		JobID primitive.ObjectID `bson:"job_id"`
	}
	if err = appliedJobsCursor.All(ctx, &appliedJobs); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to decode applied jobs"})
		return
	}

	// Extract job IDs into a slice
	appliedJobIDs := make([]primitive.ObjectID, len(appliedJobs))
	for i, app := range appliedJobs {
		appliedJobIDs[i] = app.JobID
	}

	// --- 1. Build a Dynamic Filter from URL Query Parameters ---
	filter := bson.M{"status": "open"} // Base filter: only show open jobs.

	// Note: We no longer exclude applied jobs here - we'll mark them in the response instead

	// A. Handle the "Show only eligible" toggle
	eligibleOnly, _ := strconv.ParseBool(c.Query("eligibleOnly"))
	if eligibleOnly {
		var user models.User
		if err := jc.UserCollection.FindOne(ctx, bson.M{"_id": studentID}).Decode(&user); err == nil {
			// Add comprehensive eligibility criteria to the filter
			if user.CGPA != nil {
				filter["eligibility.min_cgpa"] = bson.M{"$lte": *user.CGPA}
			}
			if user.Department != nil {
				filter["eligibility.course"] = bson.M{"$in": []string{*user.Department}}
			}
			// Add other criteria like graduation year, backlogs etc. here if needed
		}
	}

	// B. Handle the "Industry" dropdown filter
	if industry := c.Query("industry"); industry != "" {
		// This requires a more complex query (aggregation) to link jobs to companies.
		// For simplicity here, we'll assume a denormalized 'industry' field on the Job model if you add it later.
		// filter["industry"] = industry
	}

	// C. Handle the "Location" text filter
	if location := c.Query("location"); location != "" {
		filter["location"] = location
	}

	// D. Handle the "Search" text box
	if search := c.Query("search"); search != "" {
		// This creates a case-insensitive text search on the job's position/title.
		filter["position"] = bson.M{"$regex": search, "$options": "i"}
	}

	// --- 2. Execute the Query ---
	cursor, err := jc.JobCollection.Find(ctx, filter)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to fetch available jobs"})
		return
	}

	var jobs []models.Job
	if err = cursor.All(ctx, &jobs); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to decode jobs"})
		return
	}

	// --- 3. Mark which jobs the student has applied to ---
	appliedJobsMap := make(map[primitive.ObjectID]bool)
	for _, jobID := range appliedJobIDs {
		appliedJobsMap[jobID] = true
	}

	// Build response with applied status
	var jobsWithStatus []gin.H
	for _, job := range jobs {
		hasApplied := appliedJobsMap[job.ID]
		jobsWithStatus = append(jobsWithStatus, gin.H{
			"job":         job,
			"has_applied": hasApplied,
		})
	}

	// --- 4. Return the Result ---
	c.JSON(http.StatusOK, jobsWithStatus)
}
func (jc *JobController) GetJobById(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	jobIDHex := c.Param("jobId")
	jobID, err := primitive.ObjectIDFromHex(jobIDHex)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid job ID format"})
		return
	}

	// Get student ID from context
	userIDHex, _ := c.Get("userID")
	studentID, _ := primitive.ObjectIDFromHex(userIDHex.(string))

	// Check if student has already applied to this job
	count, err := jc.ApplicationCollection.CountDocuments(ctx, bson.M{"student_id": studentID, "job_id": jobID})
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to check application status"})
		return
	}
	if count > 0 {
		c.JSON(http.StatusConflict, gin.H{"error": "You have already applied to this job"})
		return
	}

	var job models.Job
	if err := jc.JobCollection.FindOne(ctx, bson.M{"_id": jobID}).Decode(&job); err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Job not found"})
		return
	}

	c.JSON(http.StatusOK, job)
}
func (jc *JobController) ApplyForJob(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	// 1. Get student and job IDs.
	userIDHex, _ := c.Get("userID")
	studentID, _ := primitive.ObjectIDFromHex(userIDHex.(string))

	jobIDHex := c.Param("jobId")
	jobID, err := primitive.ObjectIDFromHex(jobIDHex)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid job ID format"})
		return
	}

	// 2. Get resume_id from request body
	var reqBody struct {
		ResumeID string `json:"resume_id" binding:"required"`
	}
	if err := c.ShouldBindJSON(&reqBody); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "resume_id is required in request body"})
		return
	}

	resumeID, err := primitive.ObjectIDFromHex(reqBody.ResumeID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid resume_id format"})
		return
	}

	// 3. Check if the student has already applied for this job.
	count, err := jc.ApplicationCollection.CountDocuments(ctx, bson.M{"student_id": studentID, "job_id": jobID})
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to check existing applications"})
		return
	}
	if count > 0 {
		c.JSON(http.StatusConflict, gin.H{"error": "You have already applied for this job"})
		return
	}

	// 4. Verify the resume belongs to the student
	var user models.User
	if err := jc.UserCollection.FindOne(ctx, bson.M{"_id": studentID}).Decode(&user); err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "Could not find your user profile"})
		return
	}

	// Check if the provided resume_id is in the student's ActiveResumeID array
	resumeExists := false
	for _, rid := range user.ActiveResumeID {
		if rid == resumeID {
			resumeExists = true
			break
		}
	}
	if !resumeExists {
		c.JSON(http.StatusBadRequest, gin.H{"error": "The provided resume does not belong to you"})
		return
	}

	// 5. Create the new application document with the specified resume.
	newApplication := models.Application{
		ID:        primitive.NewObjectID(),
		JobID:     jobID,
		StudentID: studentID,
		ResumeID:  resumeID,
		Status:    "applied",
		AppliedOn: time.Now(),
	}

	// 6. Insert the application into the database.
	_, err = jc.ApplicationCollection.InsertOne(ctx, newApplication)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to submit application"})
		return
	}

	c.JSON(http.StatusCreated, gin.H{"message": "Application submitted successfully"})
}
