package models

import (
	"time"
	"go.mongodb.org/mongo-driver/bson/primitive"
)
type Eligibility struct {
	MinCGPA float64 `bson:"min_cgpa,omitempty"`
	Course []string `bson:"course,omitempty"`
	Skills []string `bson:"skills,omitempty"`
	Batch []string `bson:"batch,omitempty"`
}
type PlacementDrive struct {
	ID primitive.ObjectID `bson:"_id,omitempty"`
	CompanyName string `bson:"company_name"`
	Position string `bson:"position"`
	Description string `bson:"description"`
	Eligibility Eligibility `bson:"eligibility"`
	ApplicationDeadline time.Time `bson:"application_deadline"`
	DriveDate time.Time `bson:"drive_date"`
	PostedBy primitive.ObjectID `bson:"posted_by,omitempty"` // TPO or Recruiter ID
	Applicants []primitive.ObjectID `bson:"applicants,omitempty"`
	Shortlisted []primitive.ObjectID `bson:"shortlisted,omitempty"`
	Selected []primitive.ObjectID `bson:"selected,omitempty"`
	Stats map[string]interface{} `bson:"stats,omitempty"`
}