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

	// Health check endpoint (for keeping Render alive)
	router.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok", "message": "Server is running"})
	})

	// Instantiate controllers
	studentController := controllers.NewStudentController(db)
	tpoController := controllers.NewTPOController(db)
	authController := controllers.NewAuthController(db, studentController, tpoController)
	dashboardController := controllers.NewDashboardController(db)
	jobController := controllers.NewJobController(db)
	// notifController := controllers.NewNotificationController(db)

	// Admin controller for college-wide actions
	adminController := controllers.NewAdminController(db)

	// Company controller for company-related actions
	companyController := controllers.NewCompanyController(db)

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
			studentRoutes.GET("/applications/:applicationId", studentController.GetApplicationDetails)
			studentRoutes.POST("/jobs/:jobId/apply", jobController.ApplyForJob)
			studentRoutes.GET("/notifications", studentController.GetMyNotifications)
		}
		tpoRoutes := api.Group("/tpo")
		tpoRoutes.Use(middleware.AuthMiddleware("tpo"))
		{
			// Comprehensive TPO analytics dashboard
			tpoRoutes.GET("/analytics", dashboardController.GetTPOAnalyticsDashboard)
			tpoRoutes.GET("/companies", companyController.GetAllCompanies)
			// Original quick actions
			tpoRoutes.POST("/drives", dashboardController.CreateDrive)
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

			// Notifications
			tpoRoutes.POST("/notifications", dashboardController.SendNotification)
			tpoRoutes.POST("/notifications/preview", dashboardController.PreviewNotification)
			tpoRoutes.GET("/notifications", dashboardController.GetNotificationHistory)
			tpoRoutes.GET("/students/search", dashboardController.SearchStudents) // Search students of all depts for notifications

			// Students Management, own department
			tpoRoutes.GET("/students", tpoController.GetStudentsInDepartment)
		}

		// Recruiter Portal
		recruiterRoutes := api.Group("/rec")
		recruiterRoutes.Use(middleware.AuthMiddleware("rec"))
		{
			recruiterRoutes.GET("/candidates", dashboardController.GetRecruiterCandidates)
			recruiterRoutes.GET("/resumes/download-all", dashboardController.DownloadAllResumes)
			recruiterRoutes.GET("/job-drives", dashboardController.GetCompanyJobDrives)

			// New dynamic routes for detailed job drive management
			recruiterRoutes.GET("/job-drives/:jobId", dashboardController.GetJobDriveDetails)
			recruiterRoutes.GET("/job-drives/:jobId/students/:studentId", dashboardController.GetStudentDetailsForJobDrive)

			// Bulk status update with automated notifications
			recruiterRoutes.PUT("/job-drives/:jobId/students/status", dashboardController.UpdateStudentApplicationStatus)

			// Recruiter notifications
			recruiterRoutes.GET("/notifications", dashboardController.GetRecruiterNotifications)

			// Recruiter dashboard stats (candidate-focused)
			recruiterRoutes.GET("/stats", dashboardController.GetRecStats)
		}
		protected := api.Group("/")
		protected.Use(middleware.AuthMiddleware("student", "tpo", "admin", "rec"))
		{
			protected.GET("/profile/:role", authController.GetProfileByRole)
			protected.GET("/dashboard/:role", dashboardController.GetDashboardByRole)
			protected.PUT("/profile/:role", dashboardController.UpdateSkills)
		}

		// Admin-only routes
		adminRoutes := api.Group("/admin")
		adminRoutes.Use(middleware.AuthMiddleware("admin"))
		{
			// Admin: list all students with filters (department, status, search)
			adminRoutes.GET("/students", adminController.GetStudents)
			// Get all companies
			adminRoutes.GET("/companies", companyController.GetAllCompanies)
			// Add company with recruiters
			adminRoutes.POST("/company", companyController.AddCompanyWithRecruiters)
			// Add recruiter to existing company
			adminRoutes.POST("/company/:id/recruiter", companyController.AddRecruiterToCompany)
			// Add a single student
			adminRoutes.POST("/student", adminController.AddStudent)
			// Add batch of students via CSV (Cloudinary link)
			adminRoutes.POST("/students/upload-csv", adminController.AddStudentsBatch)
			// College-wide announcement (notification to all students/TPOs)
			adminRoutes.POST("/announcements", adminController.SendAnnouncement)
			// College-wide analytics endpoints
			adminRoutes.GET("/analytics/placements", adminController.GetPlacementStats)
			adminRoutes.GET("/analytics/companies", adminController.GetCompanyAnalytics)
			// Create job drive
			adminRoutes.POST("/drives", adminController.CreateJobDrive)
			// Get all job drives
			adminRoutes.GET("/drives", adminController.GetAllDrives)
			// Get specific drive details
			adminRoutes.GET("/drives/:driveId", adminController.GetDriveDetails)
			// Get applications for a specific drive
			adminRoutes.GET("/drives/:driveId/applications", adminController.GetDriveApplications)
			// Export analytics report as PDF
			adminRoutes.GET("/reports/export", adminController.ExportReport)
		}

	}
}
