package config

import (
	"context"
	"fmt"
	"log"
	"os"
	"time"

	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
	//"github.com/joho/godotenv"
)

func ConnectDB() (*mongo.Client, error) {
	uri := os.Getenv("MONGO_URI")
	if uri == "" {
		log.Fatal("MONGO_URI environment variable is not set")
	}

	fmt.Printf("Connecting to MongoDB at %s...\n", uri)

	// Set up client options with the Server API version and connection pooling
	serverAPI := options.ServerAPI(options.ServerAPIVersion1)
	clientOptions := options.Client().
		ApplyURI(uri).
		SetServerAPIOptions(serverAPI).
		SetMaxPoolSize(50).                        // Max connections in pool
		SetMinPoolSize(10).                        // Min connections to keep alive
		SetMaxConnIdleTime(30 * time.Second).      // Close idle connections after 30s
		SetConnectTimeout(10 * time.Second).       // Connection timeout
		SetServerSelectionTimeout(5 * time.Second) // Server selection timeout

	// Create a context with a 10-second timeout for the connection attempt.
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	// Connect to MongoDB.
	client, err := mongo.Connect(ctx, clientOptions)
	if err != nil {
		return nil, err
	}

	// Ping the primary server to verify that the client is connected.
	if err := client.Ping(ctx, nil); err != nil {
		return nil, fmt.Errorf("failed to connect to MongoDB: %w", err)
	}
	fmt.Println("CONNECTED TO MONGODB!")
	return client, nil
}
