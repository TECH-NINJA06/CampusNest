package models

import (
	"time"

	"go.mongodb.org/mongo-driver/bson/primitive"
)

type User struct {
	ID              primitive.ObjectID `bson:"_id,omitempty"`
	FirstName       string             `bson:"firstName"`
	LastName        string             `bson:"lastName"`
	Email           string             `bson:"email"`
	PasswordHash    string             `bson:"passwordHash"`
	Role            string             `bson:"role"`
	CreatedAt       time.Time          `bson:"createdAt"`
	UpdatedAt       time.Time          `bson:"updatedAt"`
	Gender          *string            `bson:"gender,omitempty"`
	Department      *string            `bson:"department,omitempty"`
	PlacementStatus *string            `bson:"placedStatus,omitempty" default:"Placed"`
	// --- Student-specific fields ---
	RollNumber *string  `bson:"rollNumber,omitempty"`
	CGPA       *float64 `bson:"cgpa,omitempty"`
	// Keep ActiveResumeID for backward compatibility. Prefer using `Resumes`.
	ActiveResumeID *primitive.ObjectID `bson:"activeResumeId,omitempty" json:"activeResumeId,omitempty"`
	// Resumes holds all resume document IDs uploaded by the user (most recent first).
	Resumes       []primitive.ObjectID `bson:"resumes,omitempty" json:"resumes,omitempty"`
	Skills        []string             `bson:"skills,omitempty"`
	Notifications []Notification       `bson:"notifications,omitempty"`
	// --- TPO-specific fields ---
	Qualifications []string `bson:"qualifications,omitempty"`
	// --- Recruiter-specific fields ---
	CompanyID *primitive.ObjectID `bson:"companyId,omitempty"`
}
type Notification struct {
	ID        primitive.ObjectID `bson:"_id,omitempty" json:"id"`
	Subject   string             `bson:"subject" json:"subject"`
	Message   string             `bson:"message" json:"message"`
	IsRead    bool               `bson:"isRead" json:"isRead"`
	CreatedAt time.Time          `bson:"createdAt" json:"createdAt"`
}
