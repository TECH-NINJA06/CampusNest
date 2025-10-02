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
)

type TPOController struct {
	UserCollection    *mongo.Collection
	JobCollection     *mongo.Collection
	CompanyCollection *mongo.Collection
}

func NewTPOController(db *mongo.Database) *TPOController {
	return &TPOController{
		UserCollection:    db.Collection("users"),
		JobCollection:     db.Collection("jobs"),
		CompanyCollection: db.Collection("companies"),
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
