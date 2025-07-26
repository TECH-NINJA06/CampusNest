package models

import (
	"time"
	"go.mongodb.org/mongo-driver/bson/primitive"
)

type User struct {
	ID           primitive.ObjectID `bson:"_id,omitempty"`
	FirstName    string             `bson:"firstName"`
	LastName     string             `bson:"lastName"`
	Email        string             `bson:"email"`
	PasswordHash string             `bson:"passwordHash"`
	Role         string             `bson:"role"`
	CreatedAt    time.Time          `bson:"createdAt"`
	UpdatedAt    time.Time          `bson:"updatedAt"`

	// --- Student-specific fields ---
	RollNumber      *string   `bson:"rollNumber,omitempty"`
	Department      *string   `bson:"department,omitempty"`
	CGPA            *float64  `bson:"cgpa,omitempty"`
	Skills          []string  `bson:"skills,omitempty"`
	ActiveResumeID  *primitive.ObjectID `bson:"activeResumeId,omitempty"`

	// --- Recruiter-specific fields ---
	CompanyID *primitive.ObjectID `bson:"companyId,omitempty"`
}