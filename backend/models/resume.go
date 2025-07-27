package models

import (
	"time"
	"go.mongodb.org/mongo-driver/bson/primitive"
)

type Education struct {
	Degree      string  `bson:"degree,omitempty" json:"degree,omitempty"`
	Institution string  `bson:"institution,omitempty" json:"institution,omitempty"`
	Year        string  `bson:"year,omitempty" json:"year,omitempty"`
	GPA         float64 `bson:"gpa,omitempty" json:"gpa,omitempty"`
}

type Experience struct {
	Title       string `bson:"title,omitempty" json:"title,omitempty"`
	Company     string `bson:"company,omitempty" json:"company,omitempty"`
	Years       string `bson:"years,omitempty" json:"years,omitempty"`
	Description string `bson:"description,omitempty" json:"description,omitempty"`
}

type ParsedResume struct {
	Name       string       `bson:"name,omitempty" json:"name,omitempty"`
	Contact    string       `bson:"contact,omitempty" json:"contact,omitempty"`
	Education  []Education  `bson:"education,omitempty" json:"education,omitempty"`
	Experience []Experience `bson:"experience,omitempty" json:"experience,omitempty"`
	Skills     []string     `bson:"skills,omitempty" json:"skills,omitempty"`
}

type Resume struct {
	ID         primitive.ObjectID `bson:"_id,omitempty" json:"id,omitempty"`
	StudentID  primitive.ObjectID `bson:"student_id" json:"student_id"`
	FileURL    string             `bson:"file_url" json:"file_url"`
	OCRText    string             `bson:"ocr_text,omitempty" json:"ocr_text,omitempty"`
	ParsedData ParsedResume       `bson:"parsed_data" json:"parsed_data"`
	UploadedAt time.Time          `bson:"uploaded_at" json:"uploaded_at"`
}
