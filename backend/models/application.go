package models

import (
	"time"
	"go.mongodb.org/mongo-driver/bson/primitive"
)
type Application struct {
	ID primitive.ObjectID `bson:"_id,omitempty"`
	StudentID primitive.ObjectID `bson:"student_id"`
	DriveID primitive.ObjectID `bson:"drive_id"`
	Status string `bson:"status"` // applied, shortlisted, selected, rejected
	AppliedOn time.Time `bson:"applied_on"`
	UpdatedOn time.Time `bson:"updated_on"`
	Remarks string `bson:"remarks,omitempty"`
}