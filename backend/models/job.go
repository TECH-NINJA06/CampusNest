package models

import (
	"time"

	"go.mongodb.org/mongo-driver/bson/primitive"
)

type Eligibility struct {
	MinCGPA        float64  `bson:"min_cgpa,omitempty"`
	Course         []string `bson:"course,omitempty"`
	Skills         []string `bson:"skills,omitempty"`
	Batch          []string `bson:"batch,omitempty"`
	GraduationYear int      `bson:"graduation_year,omitempty"`
	MaxBacklogs    int      `bson:"max_backlogs,omitempty"`
}
type EmbeddedCompany struct {
	CompanyID primitive.ObjectID `bson:"companyId,omitempty"`
	Name      string             `bson:"name"`
}
type Job struct {
	ID                  primitive.ObjectID `bson:"_id,omitempty"`
	CompanyName         EmbeddedCompany    `bson:"company_name"`
	Position            string             `bson:"position"`
	Description         string             `bson:"description"`
	PostedBy            primitive.ObjectID `bson:"posted_by,omitempty"` //TPO id 
	CreatedAt           time.Time          `bson:"created_at"`
	Eligibility         Eligibility        `bson:"eligibility"`
	SalaryRange         string             `bson:"salary_range,omitempty"`
	ApplicationDeadline time.Time          `bson:"application_deadline"`
	Location            string             `bson:"location,omitempty"`
	Status              string             `bson:"status,omitempty"`
}
