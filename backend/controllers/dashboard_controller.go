package controllers

import (
	"context"
	"net/http"
	"time"

	"backend/models"

	"github.com/gin-gonic/gin"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

// DashboardController holds the collections needed for dashboard data.
type DashboardController struct {
	UserCollection        *mongo.Collection
	ApplicationCollection *mongo.Collection
	JobCollection         *mongo.Collection
	ResumeCollection      *mongo.Collection // Added ResumeCollection
}
// UpdateSkillsRequest is the structure for updating skills.
type UpdateSkillsRequest struct {
	Skills []string `json:"skills" binding:"required"`
}
// NewDashboardController creates a new DashboardController.
func NewDashboardController(db *mongo.Database) *DashboardController {
	return &DashboardController{
		UserCollection:        db.Collection("users"),
		ApplicationCollection: db.Collection("applications"),
		JobCollection:         db.Collection("jobs"),
		ResumeCollection:      db.Collection("resumes"), // <-- THE FIX IS HERE
	}
}

// GetDashboardByRole acts as a router based on the user's role from their token.
func (dc *DashboardController) GetDashboardByRole(c *gin.Context) {
	// Get role from the secure JWT token (set by middleware)
	// We don't need the role from the URL, the token is the source of truth.
	roleFromToken, exists := c.Get("userRole")
	if !exists {
		c.JSON(http.StatusForbidden, gin.H{"error": "Role not found in token"})
		return
	}

	// Use a switch to call the appropriate function based on the validated role
	switch roleFromToken {
	case "student":
		dc.getStudentDashboard(c)
	case "tpo":
		dc.getTpoDashboard(c)
	case "recruiter":
		dc.getRecruiterDashboard(c)
	default:
		c.JSON(http.StatusForbidden, gin.H{"error": "Dashboard not available for this role"})
	}
}

// --- Private Helper Functions for Each Role's Dashboard ---

// getStudentDashboard fetches all data needed for the student homepage.
func (dc *DashboardController) getStudentDashboard(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	userIDHex, _ := c.Get("userID")
	studentID, err := primitive.ObjectIDFromHex(userIDHex.(string))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid user ID"})
		return
	}

	// Fetch Application Summary
	appliedCount, _ := dc.ApplicationCollection.CountDocuments(ctx, bson.M{"student_id": studentID})
	shortlistedCount, _ := dc.ApplicationCollection.CountDocuments(ctx, bson.M{"student_id": studentID, "status": "shortlisted"})
	offeredCount, _ := dc.ApplicationCollection.CountDocuments(ctx, bson.M{"student_id": studentID, "status": "offered"})
	summary := gin.H{"applied": appliedCount, "shortlisted": shortlistedCount, "offered": offeredCount}

	// Fetch Upcoming Deadlines
	deadlineFilter := bson.M{"status": "open", "application_deadline": bson.M{"$gt": time.Now()}}
	deadlineOpts := options.Find().SetSort(bson.D{{Key: "application_deadline", Value: 1}}).SetLimit(3)
	cursor, err := dc.JobCollection.Find(ctx, deadlineFilter, deadlineOpts)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to fetch upcoming deadlines"})
		return
	}
	var deadlines []models.Job
	if err = cursor.All(ctx, &deadlines); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to decode deadlines"})
		return
	}


	// Fetch Recommended Jobs
	var user models.User
	if err := dc.UserCollection.FindOne(ctx, bson.M{"_id": studentID}).Decode(&user); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Could not retrieve user data for recommendations"})
		return
	}

	var skills []string
	if user.ActiveResumeID != nil {
		var resume models.Resume
		if err := dc.ResumeCollection.FindOne(ctx, bson.M{"_id": *user.ActiveResumeID}).Decode(&resume); err == nil {
			skills = resume.ParsedData.Skills
		}
	}

	recFilter := bson.M{"status": "open"}
	if user.Department != nil {
		recFilter["eligibility.course"] = *user.Department
	}
	if len(skills) > 0 {
		recFilter["eligibility.skills"] = bson.M{"$in": skills}
	}
	if user.CGPA != nil {
		recFilter["eligibility.min_cgpa"] = bson.M{"$lte": *user.CGPA}
	}

	recOpts := options.Find().SetLimit(3)
	cursor, err = dc.JobCollection.Find(ctx, recFilter, recOpts)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to fetch recommended jobs"})
		return
	}
	var recommendations []models.Job
	if err = cursor.All(ctx, &recommendations); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to decode recommendations"})
		return
	}

	userName := user.FirstName + " " + user.LastName

	c.JSON(http.StatusOK, gin.H{
		"summary":         summary,
		"deadlines":       deadlines,
		"recommendations": recommendations,
		"userName":       userName,
	})
}

func (dc *DashboardController) getTpoDashboard(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{"message": "TPO Dashboard"})
}

func (dc *DashboardController) getRecruiterDashboard(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{"message": "Recruiter Dashboard"})
}
func (dc *DashboardController) UpdateSkills(c *gin.Context) {
    ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
    defer cancel()

    userIDHex, _ := c.Get("userID")
    studentID, _ := primitive.ObjectIDFromHex(userIDHex.(string))

    // 1. Get the new list of skills from the request body.
    var req UpdateSkillsRequest
    if err := c.ShouldBindJSON(&req); err != nil {
        c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid request format"})
        return
    }

    // 2. Create the update query to set the new skills array directly on the user document.
    update := bson.M{
        "$set": bson.M{
            "skills": req.Skills,
        },
    }

    // 3. Execute the update on the users collection.
    _, err := dc.UserCollection.UpdateByID(ctx, studentID, update)
    if err != nil {
        c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to update skills in the database"})
        return
    }

    c.JSON(http.StatusOK, gin.H{"message": "Skills updated successfully", "skills": req.Skills})
}