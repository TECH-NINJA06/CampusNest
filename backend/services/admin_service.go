package services

import (
	"context"
	"encoding/csv"
	"fmt"
	"net/http"

	"go.mongodb.org/mongo-driver/mongo"
)

type AdminService interface {
	AddStudent(studentData map[string]interface{}) error
	AddStudentsBatch(csvURL string) error
	SendAnnouncement(message string, targets []string) error
	GetPlacementStats() (map[string]interface{}, error)
	GetCompanyAnalytics() (map[string]interface{}, error)
	CreateJobDrive(jobData map[string]interface{}) error
}

type AdminServiceImpl struct {
	userCollection *mongo.Collection
}

// UserCollection returns the user collection (for controller queries)
func (as *AdminServiceImpl) UserCollection() *mongo.Collection {
	return as.userCollection
}

func NewAdminService(db *mongo.Database) AdminService {
	return &AdminServiceImpl{
		userCollection: db.Collection("users"),
	}
}

func (as *AdminServiceImpl) AddStudent(studentData map[string]interface{}) error {
	// Ensure role is student
	studentData["role"] = "student"
	_, err := as.userCollection.InsertOne(nil, studentData)
	return err
}

func (as *AdminServiceImpl) AddStudentsBatch(csvURL string) error {
	// Download CSV file
	resp, err := http.Get(csvURL)
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	reader := csv.NewReader(resp.Body)
	records, err := reader.ReadAll()
	if err != nil {
		return err
	}
	if len(records) < 2 {
		return fmt.Errorf("CSV must have header and at least one row")
	}
	header := records[0]
	var docs []interface{}
	for _, row := range records[1:] {
		student := make(map[string]interface{})
		for i, field := range header {
			student[field] = row[i]
		}
		student["role"] = "student"
		docs = append(docs, student)
	}
	if len(docs) == 0 {
		return fmt.Errorf("No students to insert")
	}
	_, err = as.userCollection.InsertMany(nil, docs)
	return err
}

func (as *AdminServiceImpl) SendAnnouncement(message string, targets []string) error {
	// Find all users with role student or tpo
	filter := map[string]interface{}{"role": map[string]interface{}{"$in": []string{"student", "tpo"}}}
	cursor, err := as.userCollection.Find(nil, filter)
	if err != nil {
		return err
	}
	defer cursor.Close(nil)
	var updates []mongo.WriteModel
	for cursor.Next(nil) {
		var user map[string]interface{}
		if err := cursor.Decode(&user); err != nil {
			continue
		}
		notif := map[string]interface{}{
			"subject":   "Announcement",
			"message":   message,
			"isRead":    false,
			"createdAt": nil,
		}
		update := mongo.NewUpdateOneModel()
		update.SetFilter(map[string]interface{}{"_id": user["_id"]})
		update.SetUpdate(map[string]interface{}{"$push": map[string]interface{}{"notifications": notif}})
		updates = append(updates, update)
	}
	if len(updates) == 0 {
		return fmt.Errorf("No users found to send announcement")
	}
	_, err = as.userCollection.BulkWrite(nil, updates)
	return err
}

func (as *AdminServiceImpl) GetPlacementStats() (map[string]interface{}, error) {
	// Example: count placed/unplaced students
	pipeline := []interface{}{
		map[string]interface{}{"$match": map[string]interface{}{"role": "student"}},
		map[string]interface{}{"$group": map[string]interface{}{
			"_id":   "$placedStatus",
			"count": map[string]interface{}{"$sum": 1},
		}},
	}
	cursor, err := as.userCollection.Aggregate(nil, pipeline)
	if err != nil {
		return nil, err
	}
	defer cursor.Close(nil)
	stats := make(map[string]interface{})
	for cursor.Next(nil) {
		var result map[string]interface{}
		if err := cursor.Decode(&result); err == nil {
			stats[result["_id"].(string)] = result["count"]
		}
	}
	return stats, nil
}

func (as *AdminServiceImpl) GetCompanyAnalytics() (map[string]interface{}, error) {
	jobsCollection := as.userCollection.Database().Collection("jobs")
	pipeline := []interface{}{
		map[string]interface{}{"$group": map[string]interface{}{
			"_id":           "$companyId",
			"jobDriveCount": map[string]interface{}{"$sum": 1},
		}},
	}
	cursor, err := jobsCollection.Aggregate(context.TODO(), pipeline)
	if err != nil {
		return nil, err
	}
	defer cursor.Close(context.TODO())
	analytics := make([]map[string]interface{}, 0)
	for cursor.Next(context.TODO()) {
		var result map[string]interface{}
		if err := cursor.Decode(&result); err == nil {
			analytics = append(analytics, result)
		}
	}
	return map[string]interface{}{"companies": analytics}, nil
}

func (as *AdminServiceImpl) CreateJobDrive(jobData map[string]interface{}) error {
	// Insert job drive into jobs collection
	jobData["createdAt"] = nil
	_, err := as.userCollection.Database().Collection("jobs").InsertOne(nil, jobData)
	return err
}
