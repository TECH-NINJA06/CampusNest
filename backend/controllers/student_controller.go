package controllers

import (
	"context"
	"log"
	"net/http"
	"time"

	"backend/models"
	"backend/services"

	"github.com/gin-gonic/gin"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
)

// StudentController holds collections for student-specific actions and service layer
type StudentController struct {
	UserCollection        *mongo.Collection
	ResumeCollection      *mongo.Collection
	ApplicationCollection *mongo.Collection

	// Service layer for microservice architecture preparation
	studentService services.StudentService
	userService    services.UserService
}

type ApplicationDetails struct {
	ID          primitive.ObjectID `bson:"_id" json:"id"`
	StudentID   primitive.ObjectID `bson:"student_id" json:"studentId"`
	AppliedOn   time.Time          `bson:"applied_on" json:"appliedOn"`
	Status      string             `bson:"status" json:"status"`
	CompanyName string             `json:"companyName"`
	Role        string             `json:"role"`
}

// NewStudentController creates a new StudentController with service dependencies
func NewStudentController(db *mongo.Database) *StudentController {
	return &StudentController{
		UserCollection:        db.Collection("users"),
		ResumeCollection:      db.Collection("resumes"),
		ApplicationCollection: db.Collection("applications"),

		// Initialize services for future microservice architecture
		studentService: services.NewStudentService(db),
		userService:    services.NewUserService(db),
	}
}

// GetMyProfile fetches the detailed profile for the currently logged-in student.
// This function is now public (starts with a capital 'G') so it can be called from other packages.
func (sc *StudentController) GetMyProfile(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	userIDHex, exists := c.Get("userID")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Could not retrieve user ID from token"})
		return
	}

	objectID, err := primitive.ObjectIDFromHex(userIDHex.(string))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid user ID format"})
		return
	}

	var user models.User
	err = sc.UserCollection.FindOne(ctx, bson.M{"_id": objectID}).Decode(&user)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "User profile not found"})
		return
	}

	var resumesList []gin.H

	// DEBUG: Log the ActiveResumeID to see what we're getting from the database
	log.Printf("DEBUG: User %s has %d resume IDs: %v", user.Email, len(user.ActiveResumeID), user.ActiveResumeID)

	// Fetch all resumes from ActiveResumeID array
	if len(user.ActiveResumeID) > 0 {
		log.Printf("DEBUG: Querying resumes collection for IDs: %v", user.ActiveResumeID)

		// First, let's see the raw documents from MongoDB
		cursor, err := sc.ResumeCollection.Find(ctx, bson.M{"_id": bson.M{"$in": user.ActiveResumeID}})
		if err == nil {
			var rawDocs []bson.M
			if err = cursor.All(ctx, &rawDocs); err == nil {
				log.Printf("DEBUG: Found %d raw documents in database", len(rawDocs))
				for i, doc := range rawDocs {
					log.Printf("DEBUG: Raw document %d: %+v", i, doc)
				}
			} else {
				log.Printf("DEBUG: Error decoding raw docs: %v", err)
			}
		}

		// Now try to decode into Resume structs
		cursor2, err := sc.ResumeCollection.Find(ctx, bson.M{"_id": bson.M{"$in": user.ActiveResumeID}})
		if err == nil {
			var fetched []models.Resume
			if err = cursor2.All(ctx, &fetched); err == nil {
				log.Printf("DEBUG: Fetched %d resumes from database", len(fetched))
				for i, r := range fetched {
					log.Printf("DEBUG: Resume %d: ID=%v, FileURL=%s, Skills=%v", i, r.ID, r.FileURL, r.ParsedData.Skills)
				}

				// Create a map for quick lookup by ID
				resumeMap := make(map[primitive.ObjectID]models.Resume)
				for _, r := range fetched {
					resumeMap[r.ID] = r
				}

				// Build resumesList preserving the order from user.ActiveResumeID
				for _, rid := range user.ActiveResumeID {
					if r, ok := resumeMap[rid]; ok {
						resumesList = append(resumesList, gin.H{
							"id":         r.ID,
							"fileURL":    r.FileURL,
							"uploadedAt": r.UploadedAt,
							"skills":     r.ParsedData.Skills,
						})
					} else {
						log.Printf("DEBUG: Resume ID %s not found in fetched resumes", rid.Hex())
					}
				}
			} else {
				log.Printf("DEBUG: Error decoding resumes: %v", err)
			}
		} else {
			log.Printf("DEBUG: Error finding resumes: %v", err)
		}
	} else {
		log.Printf("DEBUG: User has no resume IDs in activeResumeId array")
	}

	log.Printf("DEBUG: Returning %d resumes to client", len(resumesList))

	c.JSON(http.StatusOK, gin.H{
		"id":            user.ID,
		"firstName":     user.FirstName,
		"lastName":      user.LastName,
		"email":         user.Email,
		"role":          user.Role,
		"department":    user.Department,
		"cgpa":          user.CGPA,
		"skills":        user.Skills, // Return skills directly from user document
		"rollNumber":    user.RollNumber,
		"resumes":       resumesList, // Return all resumes
		"notifications": user.Notifications,
	})
}

// GetMyApplications retrieves a list of all applications submitted by the logged-in student.
func (sc *StudentController) GetMyApplications(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	userIDHex, _ := c.Get("userID")
	studentID, _ := primitive.ObjectIDFromHex(userIDHex.(string))

	// MongoDB Aggregation Pipeline to join applications with jobs
	pipeline := mongo.Pipeline{
		// Stage 1: Match applications for the current student
		{{Key: "$match", Value: bson.D{{Key: "student_id", Value: studentID}}}},
		// Stage 2: Join with the 'jobs' collection
		{{Key: "$lookup", Value: bson.D{
			{Key: "from", Value: "jobs"},
			{Key: "localField", Value: "job_id"},
			{Key: "foreignField", Value: "_id"},
			{Key: "as", Value: "jobDetails"},
		}}},
		// Stage 3: Deconstruct the jobDetails array
		{{Key: "$unwind", Value: "$jobDetails"}},
		// Stage 4: Shape the final output
		{{Key: "$project", Value: bson.D{
			{Key: "_id", Value: 1},
			{Key: "student_id", Value: 1},
			{Key: "applied_on", Value: 1},
			{Key: "status", Value: 1},
			{Key: "companyName", Value: "$jobDetails.company_name.name"},
			{Key: "role", Value: "$jobDetails.position"},
		}}},
	}

	cursor, err := sc.ApplicationCollection.Aggregate(ctx, pipeline)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to fetch applications"})
		return
	}

	var results []ApplicationDetails
	if err = cursor.All(ctx, &results); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to decode application data"})
		return
	}

	c.JSON(http.StatusOK, results)
}
