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
	studentController := controllers.NewStudentController(db)
	authController := controllers.NewAuthController(db, studentController)
	dashboardController := controllers.NewDashboardController(db)
	jobController := controllers.NewJobController(db)
	// notifController := controllers.NewNotificationController(db)

	api := router.Group("/api/v1")
	{
		//public routes
		public := api.Group("/auth")
		{
			public.POST("/login", authController.Login)
		}
		//protected routes
		studentRoutes := api.Group("/student")
		studentRoutes.Use(middleware.AuthMiddleware("student"))
		{
			studentRoutes.GET("/jobs", jobController.GetAvailableJobs)
			studentRoutes.GET("/jobs/:jobId", jobController.GetJobById)
			studentRoutes.GET("/applications", studentController.GetMyApplications)
			studentRoutes.POST("/jobs/:jobId/apply", jobController.ApplyForJob)
		}
		tpoRoutes := api.Group("/tpo")
		tpoRoutes.Use(middleware.AuthMiddleware("tpo"))
		{
			// tpoRoutes.POST("/notifications", notifController.SendNotification)
		}
		protected := api.Group("/")
		protected.Use(middleware.AuthMiddleware("student", "tpo", "admin", "rec"))
		{
			protected.GET("/profile/:role", authController.GetProfileByRole)
			protected.GET("/dashboard/:role", dashboardController.GetDashboardByRole)
			protected.PUT("/profile/:role", dashboardController.UpdateSkills)
			// protected.GET("/notifications", notifController.GetNotificationsByRole)
		}

	}
}
