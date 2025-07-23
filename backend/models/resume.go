package models
import (
	"time"
	"go.mongodb.org/mongo-driver/bson/primitive"	
)
type ParsedResume struct {
	Name string `bson:"name,omitempty"`
	Contact string `bson:"contact,omitempty"`
	Education []interface{} `bson:"education,omitempty"`
	Experience []interface{} `bson:"experience,omitempty"` //Hmm not sure bout this one
	Skills []string `bson:"skills,omitempty"`
}
type Resume struct {
	ID primitive.ObjectID `bson:"_id,omitempty"`
	StudentID primitive.ObjectID `bson:"student_id"`
	FileURL string `bson:"file_url"`
	OCRText string `bson:"ocr_text,omitempty"`
	ParsedData ParsedResume `bson:"parsed_data"`
	Tags []string `bson:"tags,omitempty"`
	UploadedAt time.Time `bson:"uploaded_at"`
}
