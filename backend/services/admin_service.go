package services

import (
	"context"
	"encoding/csv"
	"fmt"
	"net/http"
	"strconv"
	"strings"

	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
	"golang.org/x/crypto/bcrypt"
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

// normalizeStudent ensures expected field types for a student document:
// - cgpa -> float64 when possible
// - skills -> []string
// - string fields trimmed
// - role set to "student"
func normalizeStudent(raw map[string]interface{}, defaultPwdHash string) map[string]interface{} {
	// create lowercase-key map for lookup
	lower := make(map[string]interface{})
	for k, v := range raw {
		lower[strings.ToLower(k)] = v
	}

	out := make(map[string]interface{})

	// helper to set string fields
	setString := func(key string, aliases ...string) {
		// check original lower map keys
		var val interface{}
		if v, ok := lower[strings.ToLower(key)]; ok {
			val = v
		} else {
			for _, a := range aliases {
				if v, ok := lower[strings.ToLower(a)]; ok {
					val = v
					break
				}
			}
		}
		if val != nil {
			switch t := val.(type) {
			case string:
				out[key] = strings.TrimSpace(t)
			default:
				out[key] = fmt.Sprintf("%v", t)
			}
		}
	}

	setString("firstName")
	setString("lastName")
	setString("email")
	setString("rollNumber", "rollnumber")
	setString("department")
	setString("gender")
	setString("placedStatus", "placedstatus")

	// cgpa
	if v, ok := lower["cgpa"]; ok {
		switch t := v.(type) {
		case float64:
			out["cgpa"] = t
		case float32:
			out["cgpa"] = float64(t)
		case int:
			out["cgpa"] = float64(t)
		case int64:
			out["cgpa"] = float64(t)
		case string:
			s := strings.TrimSpace(t)
			if s != "" {
				if f, err := strconv.ParseFloat(strings.ReplaceAll(s, ",", "."), 64); err == nil {
					out["cgpa"] = f
				} else {
					// fallback: store original string
					out["cgpa"] = s
				}
			}
		default:
			out["cgpa"] = t
		}
	}

	// skills
	if v, ok := lower["skills"]; ok {
		switch t := v.(type) {
		case string:
			s := strings.TrimSpace(t)
			if s == "" {
				out["skills"] = []string{}
			} else {
				// prefer semicolon, then comma, then whitespace
				var parts []string
				if strings.Contains(s, ";") {
					parts = strings.Split(s, ";")
				} else if strings.Contains(s, ",") {
					parts = strings.Split(s, ",")
				} else {
					parts = strings.Fields(s)
				}
				var skills []string
				for _, p := range parts {
					if p = strings.TrimSpace(p); p != "" {
						skills = append(skills, p)
					}
				}
				out["skills"] = skills
			}
		case []string:
			out["skills"] = t
		case []interface{}:
			var skills []string
			for _, e := range t {
				skills = append(skills, fmt.Sprintf("%v", e))
			}
			out["skills"] = skills
		default:
			out["skills"] = []string{}
		}
	}

	// set role and default passwordHash if missing
	out["role"] = "student"
	if _, ok := lower["passwordhash"]; ok {
		// preserve provided passwordHash
		if v := lower["passwordhash"]; v != nil {
			out["passwordHash"] = fmt.Sprintf("%v", v)
		}
	} else {
		out["passwordHash"] = defaultPwdHash
	}

	return out
}

func (as *AdminServiceImpl) AddStudent(studentData map[string]interface{}) error {
	// generate bcrypt hash for default password
	defaultPwd := "password123"
	pwdHash, _ := bcrypt.GenerateFromPassword([]byte(defaultPwd), bcrypt.DefaultCost)

	normalized := normalizeStudent(studentData, string(pwdHash))
	ctx := context.TODO()
	_, err := as.userCollection.InsertOne(ctx, normalized)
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
	// generate bcrypt hash for default password once
	defaultPwd := "password123"
	pwdHash, _ := bcrypt.GenerateFromPassword([]byte(defaultPwd), bcrypt.DefaultCost)

	for _, row := range records[1:] {
		// skip empty rows
		if len(row) == 0 {
			continue
		}
		raw := make(map[string]interface{})
		for i, field := range header {
			if i >= len(row) {
				continue
			}
			raw[field] = strings.TrimSpace(row[i])
		}
		normalized := normalizeStudent(raw, string(pwdHash))
		docs = append(docs, normalized)
	}
	if len(docs) == 0 {
		return fmt.Errorf("No students to insert")
	}
	// Use a background context and continue on errors (ordered=false) so one bad row won't stop the entire batch
	ctx := context.TODO()
	opts := options.InsertMany().SetOrdered(false)
	_, err = as.userCollection.InsertMany(ctx, docs, opts)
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
