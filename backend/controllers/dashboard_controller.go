package controllers

import (
	"context"
	"net/http"
	"time"

	"backend/models"

	"github.com/gin-gonic/gin"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
	"go.mongodb.org/mongo-driver/bson/primitive"
)

type DashboardController struct {
	UserCollection *mongo.Collection
	ApplicationCollection *mongo.Collection
	JobCollection  *mongo.Collection
}
func NewDashboardController(db *mongo.Database) *DashboardController {
	return &DashboardController{
		UserCollection: db.Collection("users"),
		ApplicationCollection: db.Collection("applications"),
		JobCollection:  db.Collection("jobs"),
	}
}
func (dc *DashboardController) GetDashboardByRole(c *gin.Context) {
	roleFromURL := c.Param("role")

	roleFromToken, exists := c.Get("userRole")
	if !exists || roleFromURL != roleFromToken.(string) {
		c.JSON(http.StatusForbidden, gin.H{"error": "You are not authorized to access this role's data"})
		return
	}

	switch roleFromURL {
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
func (dc *DashboardController) getStudentDashboard(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	userIDHex, _ := c.Get("userID")
	studentID, err := primitive.ObjectIDFromHex(userIDHex.(string))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid user ID"})
		return
	}
	appliedCount, _ := dc.ApplicationCollection.CountDocuments(ctx, bson.M{"studentId": studentID})
	shortlistedCount, _ := dc.ApplicationCollection.CountDocuments(ctx, bson.M{"studentId": studentID, "status": "shortlisted"})
	offeredCount, _ := dc.ApplicationCollection.CountDocuments(ctx, bson.M{"studentId": studentID, "status": "offered"})

	summary := gin.H{"applied": appliedCount, "shortlisted": shortlistedCount, "offered": offeredCount}

	// Fetch Upcoming Deadlines
	deadlineFilter := bson.M{"status": "open", "applicationDeadline": bson.M{"$gt": time.Now()}}
	deadlineOpts := options.Find().SetSort(bson.D{{Key: "applicationDeadline", Value: 1}}).SetLimit(3)
	cursor, _ := dc.JobCollection.Find(ctx, deadlineFilter, deadlineOpts)
	var deadlines []models.Job
	cursor.All(ctx, &deadlines)

	// Fetch Recommended Jobs
	var user models.User
	dc.UserCollection.FindOne(ctx, bson.M{"_id": studentID}).Decode(&user)
	recFilter := bson.M{
		"status": "open",
	}
	if user.CGPA != nil {
		recFilter["eligibility.min_cgpa"] = bson.M{"$lte": *user.CGPA}
	}
	if user.Department != nil {
		recFilter["eligibility.course"] = *user.Department
	}
	if len(user.Skills) > 0 {
		recFilter["eligibility.skills"] = bson.M{"$in": user.Skills}
	}
	recOpts := options.Find().SetLimit(3)
	cursor, _ = dc.JobCollection.Find(ctx, recFilter, recOpts)
	var recommendations []models.Job
	cursor.All(ctx, &recommendations)


	c.JSON(http.StatusOK, gin.H{
		"summary":         summary,
		"deadlines":       deadlines,
		"recommendations": recommendations,
	})
}
func (dc *DashboardController) getTpoDashboard(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{"message": "TPO Dashboard"})
}
func (dc *DashboardController) getRecruiterDashboard(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{"message": "Recruiter Dashboard"})
}