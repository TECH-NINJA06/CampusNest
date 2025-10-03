package controllers

import (
	"context"
	"net/http"
	"os"
	"time"

	"backend/models"
	"backend/services"

	"github.com/gin-gonic/gin"
	"github.com/golang-jwt/jwt/v5"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
	"golang.org/x/crypto/bcrypt"
)

// AuthController holds both direct collections and service references for microservice transition
type AuthController struct {
	UserCollection    *mongo.Collection
	StudentController *StudentController // Injected dependency
	TPOController     *TPOController     // Injected dependency

	// Service layer for microservice preparation
	authService    services.AuthService
	userService    services.UserService
	studentService services.StudentService
	tpoService     services.TPOService
}

// LoginRequest is the structure for login requests.
type LoginRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required,min=6"`
}

// NewAuthController creates controller with both traditional and service-based dependencies
func NewAuthController(db *mongo.Database, sc *StudentController, tc *TPOController) *AuthController {
	return &AuthController{
		UserCollection:    db.Collection("users"),
		StudentController: sc,
		TPOController:     tc,

		// Initialize services for future microservice architecture
		authService:    services.NewAuthService(db),
		userService:    services.NewUserService(db),
		studentService: services.NewStudentService(db),
		tpoService:     services.NewTPOService(db),
	}
}

// Login function maintains exact same API but can use either approach
func (ac *AuthController) Login(c *gin.Context) {
	var req LoginRequest
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid request format"})
		return
	}

	var user models.User
	err := ac.UserCollection.FindOne(ctx, bson.M{"email": req.Email}).Decode(&user)
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Invalid email or password"})
		return
	}

	err = bcrypt.CompareHashAndPassword([]byte(user.PasswordHash), []byte(req.Password))
	if err != nil {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Invalid email or password"})
		return
	}

	token := jwt.NewWithClaims(jwt.SigningMethodHS256, jwt.MapClaims{
		"sub":  user.ID.Hex(),
		"role": user.Role,
		"exp":  time.Now().Add(time.Hour * 72).Unix(),
	})

	tokenString, err := token.SignedString([]byte(os.Getenv("JWT_SECRET")))
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Could not generate token"})
		return
	}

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

// GetProfileByRole maintains exact same behavior for compatibility
func (ac *AuthController) GetProfileByRole(c *gin.Context) {
	roleFromURL := c.Param("role")
	roleFromToken, exists := c.Get("userRole")
	if !exists || roleFromURL != roleFromToken.(string) {
		c.JSON(http.StatusForbidden, gin.H{"error": "You are not authorized to access this role's data"})
		return
	}

	switch roleFromURL {
	case "student":
		// Call the existing controller method to maintain exact functionality
		ac.StudentController.GetMyProfile(c)
	case "tpo":
		// Call the existing controller method to maintain exact functionality
		ac.TPOController.GetMyProfile(c)
	case "rec":
		c.JSON(http.StatusOK, gin.H{"message": "Welcome, Recruiter!"})
	default:
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid role specified"})
	}
}
