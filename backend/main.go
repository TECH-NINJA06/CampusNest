package main

import (
	"context"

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


	    var existingUser models.User
	    err := userCollection.FindOne(context.Background(), bson.M{"email": "student@test.com"}).Decode(&existingUser)


	    if err != nil && err != mongo.ErrNoDocuments {
	        log.Fatalf("Error checking for existing user: %v", err)
	        return
	    }


	    if err == nil {
	        fmt.Println("Test user 'student@test.com' already exists. Seeder finished.")
	        fmt.Println("---------------------------------")
	        return
	    }

	    fmt.Println("Test user not found. Creating a new one...")


	    hashedPassword, err := bcrypt.GenerateFromPassword([]byte("password123"), bcrypt.DefaultCost)
	    if err != nil {
	        log.Fatal("Failed to hash password:", err)
	    }


	    testUser := models.User{
	        ID:           primitive.NewObjectID(),
	        FirstName:    "Test",
	        LastName:     "Student",
	        Email:        "student@test.com",
	        PasswordHash: string(hashedPassword),
	        Role:         "student",

	        CreatedAt:    time.Now(),
	        UpdatedAt:    time.Now(),
	    }


	    _, err = userCollection.InsertOne(context.Background(), testUser)
	    if err != nil {
	        log.Fatal("Failed to create test user:", err)
	    }

	    fmt.Println("âœ… Test user 'student@test.com' created successfully!")
	    fmt.Println("---------------------------------")
	}
*/
func main() {

	if err := godotenv.Load(); err != nil {
		log.Fatal("Error loading .env file")
	}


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


	/*	userCollection := client.Database("campusNestDB").Collection("users")
		createTestUser(userCollection)
	*/


	if os.Getenv("GIN_MODE") == "" {
		gin.SetMode(gin.ReleaseMode)
	}
	r := gin.Default()

	cors_config := cors.Config{
		AllowOrigins:     []string{"*"},
		AllowMethods:     []string{"GET", "POST", "PUT", "DELETE", "OPTIONS"},
		AllowHeaders:     []string{"Origin", "Content-Type", "Authorization"},
		ExposeHeaders:    []string{"Content-Length"},
		AllowCredentials: false,
	}
	r.Use(cors.New(cors_config))


	routes.SetupRoutes(r, client)


	port := "8080"
	if p := os.Getenv("PORT"); p != "" {
		port = p
	}

	if err := r.Run(":" + port); err != nil {
		log.Fatal("Error starting server:", err)
	}
	log.Printf("Server started on port %s", port)
}
