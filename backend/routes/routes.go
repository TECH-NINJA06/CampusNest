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
	tpoController := controllers.NewTPOController(db)
	authController := controllers.NewAuthController(db, studentController, tpoController)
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
			// Original quick actions
			tpoRoutes.POST("/drives", dashboardController.CreateDrive)
			tpoRoutes.POST("/notifications", dashboardController.SendNotification)
			tpoRoutes.POST("/reports", dashboardController.GenerateReport)

			// Manage Drives/Jobs functionality
			tpoRoutes.GET("/drives", dashboardController.GetAllDrives)
			tpoRoutes.GET("/drives/:driveId", dashboardController.GetDriveDetails)
			tpoRoutes.GET("/drives/:driveId/applications", dashboardController.GetDriveApplications)
			tpoRoutes.PUT("/drives/:driveId/status", dashboardController.UpdateDriveStatus)

			// Advanced Analytics & Reports
			tpoRoutes.GET("/analytics/company-placements", dashboardController.GetCompanyWisePlacements)
			tpoRoutes.GET("/analytics/salary", dashboardController.GetSalaryAnalytics)
			tpoRoutes.GET("/analytics/trends", dashboardController.GetPlacementTrends)
			tpoRoutes.GET("/reports/export", dashboardController.ExportReport)

			// Enhanced Notifications
			tpoRoutes.GET("/notifications/audiences", dashboardController.GetNotificationAudiences)
			tpoRoutes.POST("/notifications/preview", dashboardController.PreviewNotification)
			tpoRoutes.GET("/notifications/history", dashboardController.GetNotificationHistory)

			// Students Management
			tpoRoutes.GET("/students", tpoController.GetStudentsInDepartment)
		}

		// Recruiter Portal
		recruiterRoutes := api.Group("/recruiter")
		recruiterRoutes.Use(middleware.AuthMiddleware("rec"))
		{
			recruiterRoutes.GET("/candidates", dashboardController.GetRecruiterCandidates)
			recruiterRoutes.GET("/resumes/download-all", dashboardController.DownloadAllResumes)
			recruiterRoutes.GET("/job-drives", dashboardController.GetCompanyJobDrives)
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
