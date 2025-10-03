package controllers

import (
	"context"
	"net/http"
	"time"

	"backend/models"
	"backend/services"

	"github.com/gin-gonic/gin"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
)

type TPOController struct {
	UserCollection    *mongo.Collection
	JobCollection     *mongo.Collection
	CompanyCollection *mongo.Collection

	// Service layer for microservice architecture preparation
	tpoService     services.TPOService
	userService    services.UserService
	jobService     services.JobService
	companyService services.CompanyService
}

func NewTPOController(db *mongo.Database) *TPOController {
	return &TPOController{
		UserCollection:    db.Collection("users"),
		JobCollection:     db.Collection("jobs"),
		CompanyCollection: db.Collection("companies"),

		// Initialize services for future microservice architecture
		tpoService:     services.NewTPOService(db),
		userService:    services.NewUserService(db),
		jobService:     services.NewJobService(db),
		companyService: services.NewCompanyService(db),
	}
}

func (tc *TPOController) GetMyProfile(c *gin.Context) {
	// Get TPO user ID from JWT (set by middleware)
	userIDStr, exists := c.Get("userID")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}

	tpoID, err := primitive.ObjectIDFromHex(userIDStr.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Invalid user ID"})
		return
	}

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	// Fetch TPO user
	var tpo models.User
	err = tc.UserCollection.FindOne(ctx, bson.M{"_id": tpoID, "role": "tpo"}).Decode(&tpo)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "TPO not found"})
		return
	}

	// Count students in TPO's department
	studentCount, _ := tc.UserCollection.CountDocuments(ctx, bson.M{
		"role":       "student",
		"department": tpo.Department,
	})

	// Count drives posted by this TPO
	jobCount, _ := tc.JobCollection.CountDocuments(ctx, bson.M{
		"posted_by": tpoID,
	})

	// Count all companies
	companyCount, _ := tc.CompanyCollection.CountDocuments(ctx, bson.M{})

	// Respond with all info
	c.JSON(http.StatusOK, gin.H{
		"profile": gin.H{
			"id":             tpo.ID,
			"firstName":      tpo.FirstName,
			"lastName":       tpo.LastName,
			"email":          tpo.Email,
			"role":           tpo.Role,
			"gender":         tpo.Gender,
			"department":     tpo.Department,
			"qualifications": tpo.Qualifications,
			"createdAt":      tpo.CreatedAt,
			"updatedAt":      tpo.UpdatedAt,
		},
		"totalStudents":      studentCount,
		"actualDrives":       jobCount,
		"companiesOnboarded": companyCount,
	})
}

func (tc *TPOController) GetStudentsInDepartment(c *gin.Context) {
	// Get TPO user ID from JWT (set by middleware)
	userIDStr, exists := c.Get("userID")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized"})
		return
	}

	tpoID, err := primitive.ObjectIDFromHex(userIDStr.(string))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Invalid user ID"})
		return
	}

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	// Fetch TPO user to get department
	var tpo models.User
	err = tc.UserCollection.FindOne(ctx, bson.M{"_id": tpoID, "role": "tpo"}).Decode(&tpo)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "TPO not found"})
		return
	}

	// Build query to get students from TPO's department
	query := bson.M{
		"role": "student",
	}

	// Filter by TPO's department if department is set
	if tpo.Department != nil && *tpo.Department != "" {
		query["department"] = *tpo.Department
	}

	// Add search functionality
	search := c.Query("search")
	if search != "" {
		// Search by firstName, lastName, or rollNumber
		query["$or"] = []bson.M{
			{"firstName": bson.M{"$regex": search, "$options": "i"}},
			{"lastName": bson.M{"$regex": search, "$options": "i"}},
			{"rollNumber": bson.M{"$regex": search, "$options": "i"}},
		}
	}

	// Get students from the department
	cursor, err := tc.UserCollection.Find(ctx, query)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to fetch students"})
		return
	}
	defer cursor.Close(ctx)

	var students []models.User
	if err = cursor.All(ctx, &students); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to decode students"})
		return
	}

	// Calculate placement statistics and prepare response data
	placedCount := 0
	unplacedCount := 0
	studentData := make([]gin.H, len(students))

	for i, student := range students {
		// Get placement status from user model
		placementStatus := "Unplaced"
		if student.PlacementStatus != nil && *student.PlacementStatus != "" {
			placementStatus = *student.PlacementStatus
		}

		// Count for statistics
		if placementStatus == "Placed" {
			placedCount++
		} else {
			unplacedCount++
		}

		studentData[i] = gin.H{
			"id":              student.ID,
			"firstName":       student.FirstName,
			"lastName":        student.LastName,
			"email":           student.Email,
			"rollNumber":      student.RollNumber,
			"department":      student.Department,
			"cgpa":            student.CGPA,
			"placementStatus": placementStatus,
			"skills":          student.Skills,
		}
	}

	// Calculate placement rate
	totalStudents := len(students)
	placementRate := 0.0
	if totalStudents > 0 {
		placementRate = float64(placedCount) / float64(totalStudents) * 100
	}

	// Respond with students data and statistics
	c.JSON(http.StatusOK, gin.H{
		"students": studentData,
		"statistics": gin.H{
			"totalStudents":    totalStudents,
			"placedStudents":   placedCount,
			"unplacedStudents": unplacedCount,
			"placementRate":    placementRate,
		},
	})
}
