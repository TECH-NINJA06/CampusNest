package main

import (
	"context"
	//	"fmt"
	"log"
	"os"

	"backend/config"
	"backend/routes"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
)

/*
	func createTestUser(userCollection *mongo.Collection) {
	    fmt.Println("--- Running Test User Seeder ---")

	    // Check if the user already exists
	    var existingUser models.User
	    err := userCollection.FindOne(context.Background(), bson.M{"email": "student@test.com"}).Decode(&existingUser)

	    // mongo.ErrNoDocuments means the user doesn't exist, which is what we want.
	    if err != nil && err != mongo.ErrNoDocuments {
	        log.Fatalf("Error checking for existing user: %v", err)
	        return
	    }

	    // If the user was found (err == nil)
	    if err == nil {
	        fmt.Println("Test user 'student@test.com' already exists. Seeder finished.")
	        fmt.Println("---------------------------------")
	        return
	    }

	    fmt.Println("Test user not found. Creating a new one...")

	    // Hash the password
	    hashedPassword, err := bcrypt.GenerateFromPassword([]byte("password123"), bcrypt.DefaultCost)
	    if err != nil {
	        log.Fatal("Failed to hash password:", err)
	    }

	    // Create the new user object
	    testUser := models.User{
	        ID:           primitive.NewObjectID(),
	        FirstName:    "Test",
	        LastName:     "Student",
	        Email:        "student@test.com",
	        PasswordHash: string(hashedPassword),
	        Role:         "student",
	        // Add CreatedAt and UpdatedAt if they are required fields in your model
	        CreatedAt:    time.Now(),
	        UpdatedAt:    time.Now(),
	    }

	    // Insert the user into the database
	    _, err = userCollection.InsertOne(context.Background(), testUser)
	    if err != nil {
	        log.Fatal("Failed to create test user:", err)
	    }

	    fmt.Println("✅ Test user 'student@test.com' created successfully!")
	    fmt.Println("---------------------------------")
	}
*/
func main() {
	//load Environment Variables
	if err := godotenv.Load(); err != nil {
		log.Fatal("Error loading .env file")
	}

	//connect DB
	client, err := config.ConnectDB()
	if err != nil {
		log.Fatal("Error connecting to database:", err)
	}
	defer func() {
		if err = client.Disconnect(context.TODO()); err != nil {
			log.Fatal("Error disconnecting from database:", err)
		}
	}()
	log.Println("Database connection established successfully")

	//test
	/*	userCollection := client.Database("campusNestDB").Collection("users")
		createTestUser(userCollection) // Call the seeder function
	*/
	//Initialize Gin router
	// Set Gin to release mode in production
	if os.Getenv("GIN_MODE") == "" {
		gin.SetMode(gin.ReleaseMode)
	}
	r := gin.Default()
	//CORS configuration
	cors_config := cors.Config{
		AllowOrigins:     []string{"*"},
		AllowMethods:     []string{"GET", "POST", "PUT", "DELETE", "OPTIONS"},
		AllowHeaders:     []string{"Origin", "Content-Type", "Authorization"},
		ExposeHeaders:    []string{"Content-Length"},
		AllowCredentials: false, // Changed from true - cannot use credentials with wildcard origins
	}
	r.Use(cors.New(cors_config))

	//Setup routes
	routes.SetupRoutes(r, client)

	// Start the server (use PORT env var for Render compatibility)
	port := "8080"
	if p := os.Getenv("PORT"); p != "" {
		port = p
	}

	if err := r.Run(":" + port); err != nil {
		log.Fatal("Error starting server:", err)
	}
	log.Printf("Server started on port %s", port)
}
