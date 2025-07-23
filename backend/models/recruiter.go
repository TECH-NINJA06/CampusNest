//THis is optional lets see
package models

import "go.mongodb.org/mongo-driver/bson/primitive"

type Recruiter struct {
	ID          primitive.ObjectID   `bson:"_id,omitempty"`
	CompanyName string               `bson:"company_name"`
	ContactInfo map[string]string    `bson:"contact_info"`
	Drives      []primitive.ObjectID `bson:"drives,omitempty"` // References to PlacementDrives
}