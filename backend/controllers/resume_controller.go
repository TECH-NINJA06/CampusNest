package controllers

import (
	"backend/models"
	"bytes"
	"context"
	"encoding/json"
	"net/http"
	"os"
	"os/exec"
	"path/filepath"
	"time"

	"github.com/gin-gonic/gin"
	"go.mongodb.org/mongo-driver/bson/primitive"
	"go.mongodb.org/mongo-driver/mongo"
)

type ResumeController struct {
	Collection *mongo.Collection
}

// Constructor
func NewResumeController(db *mongo.Database) *ResumeController {
	return &ResumeController{
		Collection: db.Collection("resumes"),
	}
}

// UploadResume handles resume upload and parsing
func (rc *ResumeController) UploadResume(c *gin.Context) {
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()

	// Get student ID from context (set by AuthMiddleware)
	userIDRaw, exists := c.Get("userID")
	if !exists {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "Unauthorized: no user ID in context"})
		return
	}
	userID, err := primitive.ObjectIDFromHex(userIDRaw.(string))
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid user ID"})
		return
	}

	// Get uploaded PDF
	file, err := c.FormFile("resume")
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Resume file is required"})
		return
	}

	// Save to local path
	savePath := filepath.Join("uploads", file.Filename)
	if err := c.SaveUploadedFile(file, savePath); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to save file"})
		return
	}

	// Run Python script
	cmd := exec.Command("python3", "ML/models/resume.py", savePath)
	var stdout bytes.Buffer
	cmd.Stdout = &stdout
	cmd.Stderr = os.Stderr

	err = cmd.Run()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to execute resume parser"})
		return
	}

	// Parse JSON output from Python
	var parsed models.ParsedResume
	if err := json.Unmarshal(stdout.Bytes(), &parsed); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to parse Python output"})
		return
	}

	// Build Resume document
	resume := models.Resume{
		ID:         primitive.NewObjectID(),
		StudentID:  userID,
		FileURL:    savePath, // or cloud URL if hosted
		OCRText:    "",       // Optional: if your parser returns OCR text, add here
		ParsedData: parsed,
		UploadedAt: time.Now(),
	}

	// Insert into MongoDB
	_, err = rc.Collection.InsertOne(ctx, resume)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to save resume in DB"})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "Resume uploaded and parsed", "data": resume})
}
