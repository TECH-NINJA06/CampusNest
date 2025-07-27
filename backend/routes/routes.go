package routes

import (
	"backend/controllers"
	"backend/middleware"

	"github.com/gin-gonic/gin"
	"go.mongodb.org/mongo-driver/mongo"
)

// SetupRoutes configures all the application's routes.
func SetupRoutes(router *gin.Engine, client *mongo.Client) {
	db := client.Database("campusNestDB")

	// Instantiate controllers
	authController := controllers.NewAuthController(db)
	resumeController := controllers.NewResumeController(db)

	// --- Public Routes ---
	public := router.Group("/api/v1/auth")
	{
		public.POST("/login", authController.Login)
	}

	// --- Protected Routes ---
	protected := router.Group("/api/v1")
	// Resume Upload and View
	protected.POST("/resume/upload", resumeController.UploadResume)
	protected.GET("/resume/me", resumeController.GetMyResume)

	protected.Use(middleware.AuthMiddleware("student", "tpo", "admin", "recruiter")) // Allow all roles for now
	{
		// Add a route to get the current user's profile
		protected.GET("/profile", authController.GetMyProfile)
		protected.POST("/resume/upload", resumeController.UploadResume)
		protected.GET("/resume/me", resumeController.GetMyResume)
	}
}
