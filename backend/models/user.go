package models

import (
	"time"
	"go.mongodb.org/mongo-driver/bson/primitive"
)
type User struct {
	ID primitive.ObjectID `bson:"_id,omitempty"`
	Name string             `bson:"name"`
	Email string            `bson:"email"`
	Password string          `bson:"password"`
	Role string             `bson:"role"`
	CreatedAt time.Time      `bson:"created_at"`
	Profile interface{}		`bson:"profile"`  //Can be student or TPO
}
type TPOProfile struct {
	ContactNo string `bson:"contact_no,omitempty"`
	Department string `bson:"department,omitempty"`
	Permissions []string `bson:"permissions,omitempty"`
}
type StudentProfile struct {
	RollNo string `bson:"roll_no,omitempty"`
	Course string `bson:"course,omitempty"`
	Department string `bson:"department,omitempty"`
	CGPA float64 `bson:"cgpa,omitempty"`
	Batch string `bson:"batch,omitempty"`
	Skills []string `bson:"skills,omitempty"`
	Applications []primitive.ObjectID `bson:"applications,omitempty"`
}