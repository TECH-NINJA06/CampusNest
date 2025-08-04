package controllers

import (
	"context"
	"net/http"
	"os"
	"time"

	"backend/models" 

	"github.com/gin-gonic/gin"
	"github.com/golang-jwt/jwt/v5"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
	"golang.org/x/crypto/bcrypt"
)

// --- Structs ---

// AuthController holds the database collection.
type AuthController struct {
	UserCollection *mongo.Collection
	ResumeCollection *mongo.Collection
}

// LoginRequest defines the structure for the login request body.
type LoginRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required"`
}

// --- Constructor ---

// NewAuthController creates and returns a new AuthController.
func NewAuthController(db *mongo.Database) *AuthController {
	return &AuthController{
		UserCollection: db.Collection("users"),
	}
}

// --- Controller Functions ---

// Login handles the user login process.
func (ac *AuthController) Login(c *gin.Context) {
	var req LoginRequest
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	// 1. Bind and validate the incoming JSON payload.
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid request format"})
		return
	}

	// 2. Find the user by email in the database.
	var user models.User
	err := ac.UserCollection.FindOne(ctx, bson.M{"email": req.Email}).Decode(&user)
	if err != nil {
		// This handles both "user not found" and other database errors.
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Invalid email or password"})
		return
	}

	// 3. Compare the provided password with the stored hash.
	err = bcrypt.CompareHashAndPassword([]byte(user.PasswordHash), []byte(req.Password))
	if err != nil {
		// If the hash doesn't match, return an error.
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Invalid email or password"})
		return
	}

	// 4. Generate a new JWT token for the authenticated user.
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, jwt.MapClaims{
		"sub":  user.ID, // Subject (user's unique ID)
		"role": user.Role,
		"exp":  time.Now().Add(time.Hour * 72).Unix(), // Token expires in 72 hours
	})

	// Sign the token with the secret key from the .env file.
	tokenString, err := token.SignedString([]byte(os.Getenv("JWT_SECRET")))
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Could not generate token"})
		return
	}

	// 5. Return the token and user info.
	c.JSON(http.StatusOK, gin.H{
		"token": tokenString,
		"user": gin.H{
			"id":        user.ID,
			"firstName": user.FirstName,
			"email":     user.Email,
			"role":      user.Role,
		},
	})
}
func (ac *AuthController) GetProfileByRole(c *gin.Context) {
	// Get role from the URL parameter
	roleFromURL := c.Param("role")
	
	// Get role from the secure JWT token (set by middleware)
	roleFromToken, exists := c.Get("userRole")
	if !exists || roleFromURL != roleFromToken.(string) {
		c.JSON(http.StatusForbidden, gin.H{"error": "You are not authorized to access this role's data"})
		return
	}

	// Use a switch to call the appropriate function based on the validated role
	switch roleFromURL {
	case "student":
		ac.getStudentProfile(c)
	case "tpo":
		ac.getTpoProfile(c)
	case "recruiter":
		ac.getRecruiterProfile(c)
	default:
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid role specified"})
	}
}
// getStudentProfile fetches the detailed profile for a student.
func (ac *AuthController) getStudentProfile(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	// 1. Get the user's ID from the context.
	// This value is set by the AuthMiddleware after validating the token.
	userIDHex, exists := c.Get("userID")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Could not retrieve user ID from token"})
		return
	}

	// Convert the userID from the context (which is an interface{}) to an ObjectID
	objectID, err := primitive.ObjectIDFromHex(userIDHex.(string))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid user ID format"})
		return
	}

	// 2. Find the user in the database using their ID.
	var user models.User
	err = ac.UserCollection.FindOne(ctx, bson.M{"_id": objectID}).Decode(&user)
	if err != nil {
		c.JSON(http.StatusNotFound, gin.H{"error": "User profile not found"})
		return
	}
	ResumeLink := ""
	if user.ActiveResumeID != nil {
		var resume models.Resume
		err = ac.ResumeCollection.FindOne(ctx, bson.M{"_id": user.ActiveResumeID}).Decode(&resume)
		if err == nil {
			ResumeLink = resume.FileURL
		} else if err != mongo.ErrNoDocuments {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Error fetching resume"})
			return
		}
	}
	// 3. Return the full user profile (excluding the password hash).
	c.JSON(http.StatusOK, gin.H{
		"id":           user.ID,
		"firstName":    user.FirstName,
		"lastName":     user.LastName,
		"email":        user.Email,
		"role":         user.Role,
		"department":   user.Department,
		"cgpa":         user.CGPA,
		"skills":       user.Skills,
		"rollNumber":   user.RollNumber,
		"resumeLink":   ResumeLink,
	})
}
func (ac *AuthController) getTpoProfile(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{"message": "Welcome, TPO! "})
}

// getRecruiterProfile (Placeholder for future development)
func (ac *AuthController) getRecruiterProfile(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{"message": "Welcome, Recruiter! "})
}