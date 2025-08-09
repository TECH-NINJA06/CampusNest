package controllers

import (
	"context"
	"net/http"
	"time"
	"strconv"
	"backend/models"

	"github.com/gin-gonic/gin"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
)

// JobController holds the collections needed for job-related operations.
type JobController struct {
	JobCollection  *mongo.Collection
	UserCollection *mongo.Collection
}

// NewJobController creates a new JobController.
func NewJobController(db *mongo.Database) *JobController {
	return &JobController{
		JobCollection:  db.Collection("jobs"),
		UserCollection: db.Collection("users"),
	}
}

// getStudentAvailableJobs fetches jobs for students with smart filtering.
func (jc *JobController) GetAvailableJobs(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	// --- 1. Build a Dynamic Filter from URL Query Parameters ---
	filter := bson.M{"status": "open"} // Base filter: only show open jobs.

	// A. Handle the "Show only eligible" toggle
	eligibleOnly, _ := strconv.ParseBool(c.Query("eligibleOnly"))
	if eligibleOnly {
		userIDHex, _ := c.Get("userID")
		studentID, _ := primitive.ObjectIDFromHex(userIDHex.(string))

		var user models.User
		if err := jc.UserCollection.FindOne(ctx, bson.M{"_id": studentID}).Decode(&user); err == nil {
			// Add comprehensive eligibility criteria to the filter
			if user.CGPA != nil {
				filter["eligibility.min_cgpa"] = bson.M{"$lte": *user.CGPA}
			}
			if user.Department != nil {
				filter["eligibility.course"] = *user.Department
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

	// --- 3. Return the Result ---
	c.JSON(http.StatusOK, jobs)
}
