package controllers

import (
	"backend/services"
	"bytes"
	"context"
	"encoding/json"
	"fmt"
	"mime/multipart"
	"net/http"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/jung-kurt/gofpdf"
	"go.mongodb.org/mongo-driver/bson"
	"go.mongodb.org/mongo-driver/mongo"
	"go.mongodb.org/mongo-driver/mongo/options"
)

type AdminController struct {
	adminService services.AdminService
}

// Export analytics report as PDF
func (ac *AdminController) ExportReport(c *gin.Context) {
	reportType := c.Query("type")
	if reportType != "pdf" {
		c.JSON(400, gin.H{"error": "Only PDF export supported"})
		return
	}
	// Placement stats and company analytics (still included at top)
	placementStats, _ := ac.adminService.GetPlacementStats()
	companyAnalytics, _ := ac.adminService.GetCompanyAnalytics()

	// Fetch all students
	studentsByDept := make(map[string][]map[string]interface{})
	// Query all students
	filter := map[string]interface{}{"role": "student"}
	cursor, err := ac.adminService.(*services.AdminServiceImpl).UserCollection().Find(c, filter)
	if err == nil {
		defer cursor.Close(c)
		for cursor.Next(c) {
			var s map[string]interface{}
			if err := cursor.Decode(&s); err == nil {
				dept := "Unknown"
				if d, ok := s["department"].(string); ok && d != "" {
					dept = d
				} else if dptr, ok := s["department"].(*string); ok && dptr != nil {
					dept = *dptr
				}
				studentsByDept[dept] = append(studentsByDept[dept], s)
			}
		}
	}

	pdf := gofpdf.New("P", "mm", "A4", "")
	pdf.AddPage()
	pdf.SetFont("Arial", "B", 16)
	pdf.Cell(40, 10, "College Placement & Company Analytics Report")
	pdf.Ln(12)
	pdf.SetFont("Arial", "", 12)
	pdf.Cell(40, 10, "Placement Stats:")
	pdf.Ln(8)
	for k, v := range placementStats {
		pdf.Cell(40, 8, fmt.Sprintf("%s: %v", k, v))
		pdf.Ln(6)
	}
	pdf.Ln(8)
	pdf.Cell(40, 10, "Company Analytics:")
	pdf.Ln(8)
	if companies, ok := companyAnalytics["companies"].([]map[string]interface{}); ok {
		for _, comp := range companies {
			pdf.Cell(40, 8, fmt.Sprintf("CompanyID: %v, JobDrives: %v", comp["_id"], comp["jobDriveCount"]))
			pdf.Ln(6)
		}
	}
	pdf.Ln(12)
	pdf.SetFont("Arial", "B", 14)
	pdf.Cell(40, 10, "Student List (Department-wise)")
	pdf.Ln(10)
	pdf.SetFont("Arial", "B", 10)
	for dept, students := range studentsByDept {
		pdf.Cell(40, 8, fmt.Sprintf("Department: %s", dept))
		pdf.Ln(7)
		// Table header
		pdf.SetFont("Arial", "B", 9)
		pdf.CellFormat(30, 7, "Name", "1", 0, "C", false, 0, "")
		pdf.CellFormat(40, 7, "Email", "1", 0, "C", false, 0, "")
		pdf.CellFormat(25, 7, "Roll No", "1", 0, "C", false, 0, "")
		pdf.CellFormat(20, 7, "Placed", "1", 0, "C", false, 0, "")
		pdf.CellFormat(30, 7, "Company", "1", 0, "C", false, 0, "")
		pdf.CellFormat(25, 7, "Role", "1", 0, "C", false, 0, "")
		pdf.CellFormat(20, 7, "Salary", "1", 0, "C", false, 0, "")
		pdf.Ln(-1)
		pdf.SetFont("Arial", "", 9)
		for _, s := range students {
			name := fmt.Sprintf("%v %v", s["firstName"], s["lastName"])
			email := fmt.Sprintf("%v", s["email"])
			roll := fmt.Sprintf("%v", s["rollNumber"])
			placed := fmt.Sprintf("%v", s["placedStatus"])
			company := ""
			role := ""
			salary := ""
			if placed == "Placed" {
				if c, ok := s["company"]; ok {
					company = fmt.Sprintf("%v", c)
				}
				if r, ok := s["role"]; ok {
					role = fmt.Sprintf("%v", r)
				}
				if sal, ok := s["salary"]; ok {
					salary = fmt.Sprintf("%v", sal)
				}
			}
			pdf.CellFormat(30, 7, name, "1", 0, "L", false, 0, "")
			pdf.CellFormat(40, 7, email, "1", 0, "L", false, 0, "")
			pdf.CellFormat(25, 7, roll, "1", 0, "L", false, 0, "")
			pdf.CellFormat(20, 7, placed, "1", 0, "L", false, 0, "")
			pdf.CellFormat(30, 7, company, "1", 0, "L", false, 0, "")
			pdf.CellFormat(25, 7, role, "1", 0, "L", false, 0, "")
			pdf.CellFormat(20, 7, salary, "1", 0, "L", false, 0, "")
			pdf.Ln(-1)
		}
		pdf.Ln(5)
	}

	// Write PDF to buffer
	var buf bytes.Buffer
	err = pdf.Output(&buf)
	if err != nil {
		c.JSON(500, gin.H{"error": "Failed to generate PDF"})
		return
	}

	// Upload to Cloudinary (multipart/form-data)
	cloudinaryURL := os.Getenv("CLOUDINARY_URL")
	if cloudinaryURL == "" {
		c.JSON(500, gin.H{"error": "CLOUDINARY_URL not set in environment"})
		return
	}

	var b bytes.Buffer
	mw := multipart.NewWriter(&b)
	fileWriter, err := mw.CreateFormFile("file", "report.pdf")
	if err != nil {
		c.JSON(500, gin.H{"error": "Failed to create multipart form"})
		return
	}
	_, err = fileWriter.Write(buf.Bytes())
	if err != nil {
		c.JSON(500, gin.H{"error": "Failed to write PDF to form"})
		return
	}
	mw.WriteField("upload_preset", "campusNest")
	err = mw.Close()
	if err != nil {
		c.JSON(500, gin.H{"error": "Failed to finalize multipart form"})
		return
	}

	cloudName := extractCloudName(cloudinaryURL)
	url := "https://api.cloudinary.com/v1_1/" + cloudName + "/auto/upload"
	req, err := http.NewRequest("POST", url, &b)
	if err != nil {
		c.JSON(500, gin.H{"error": "Failed to create Cloudinary request"})
		return
	}
	req.Header.Set("Content-Type", mw.FormDataContentType())

	resp, err := http.DefaultClient.Do(req)
	if err != nil {
		c.JSON(500, gin.H{"error": "Failed to upload to Cloudinary"})
		return
	}
	defer resp.Body.Close()
	var result map[string]interface{}
	json.NewDecoder(resp.Body).Decode(&result)
	if url, ok := result["secure_url"].(string); ok {
		c.JSON(200, gin.H{"cloudinary_url": url})
	} else {
		c.JSON(500, gin.H{"error": "Cloudinary upload failed", "details": result})
	}
}

// Helper to extract cloud name from cloudinary:// URL
func extractCloudName(cloudinaryURL string) string {
	// cloudinary://api_key:api_secret@cloud_name
	parts := strings.Split(cloudinaryURL, "@")
	if len(parts) == 2 {
		return parts[1]
	}
	return ""
}

func NewAdminController(db *mongo.Database) *AdminController {
	return &AdminController{
		adminService: services.NewAdminService(db),
	}
}

// Add a single student
func (ac *AdminController) AddStudent(c *gin.Context) {
	var studentData map[string]interface{}
	if err := c.ShouldBindJSON(&studentData); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid request", "details": err.Error()})
		return
	}
	err := ac.adminService.AddStudent(studentData)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to add student", "details": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"message": "Student added successfully"})
}

// Add batch of students via CSV (Cloudinary link)
func (ac *AdminController) AddStudentsBatch(c *gin.Context) {
	var req struct {
		CSVUrl string `json:"csvUrl"`
	}
	if err := c.ShouldBindJSON(&req); err != nil || req.CSVUrl == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Missing or invalid csvUrl"})
		return
	}
	err := ac.adminService.AddStudentsBatch(req.CSVUrl)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to add students batch", "details": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"message": "Batch of students added successfully"})
}

// College-wide announcement (notification to all students/TPOs)
func (ac *AdminController) SendAnnouncement(c *gin.Context) {
	var req struct {
		Message string `json:"message"`
	}
	if err := c.ShouldBindJSON(&req); err != nil || req.Message == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Missing or invalid message"})
		return
	}
	err := ac.adminService.SendAnnouncement(req.Message, nil)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to send announcement", "details": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"message": "Announcement sent to all students and TPOs"})
}

// College-wide placement stats
func (ac *AdminController) GetPlacementStats(c *gin.Context) {
	// collect supported query params and forward to service
	filters := map[string]string{}
	if v := c.Query("from"); v != "" {
		filters["from"] = v
	}
	if v := c.Query("to"); v != "" {
		filters["to"] = v
	}
	if v := c.Query("department"); v != "" {
		filters["department"] = v
	}
	if v := c.Query("interval"); v != "" {
		filters["interval"] = v
	}
	if v := c.Query("limit"); v != "" {
		filters["limit"] = v
	}
	if v := c.Query("drives"); v != "" {
		filters["drives"] = v
	}

	// If underlying implementation supports filters, use it.
	if impl, ok := ac.adminService.(*services.AdminServiceImpl); ok {
		stats, err := impl.GetPlacementStatsWithFilters(filters)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to get placement stats", "details": err.Error()})
			return
		}
		c.JSON(http.StatusOK, stats)
		return
	}
	// fallback
	stats, err := ac.adminService.GetPlacementStats()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to get placement stats", "details": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"stats": stats})
}

// Company-wise analytics
func (ac *AdminController) GetCompanyAnalytics(c *gin.Context) {
	filters := map[string]string{}
	if v := c.Query("from"); v != "" {
		filters["from"] = v
	}
	if v := c.Query("to"); v != "" {
		filters["to"] = v
	}
	if v := c.Query("limit"); v != "" {
		filters["limit"] = v
	}

	if impl, ok := ac.adminService.(*services.AdminServiceImpl); ok {
		analytics, err := impl.GetCompanyAnalyticsWithFilters(filters)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to get company analytics", "details": err.Error()})
			return
		}
		c.JSON(http.StatusOK, analytics)
		return
	}
	analytics, err := ac.adminService.GetCompanyAnalytics()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to get company analytics", "details": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"analytics": analytics})
}

// Create job drive
func (ac *AdminController) CreateJobDrive(c *gin.Context) {
	var jobData map[string]interface{}
	if err := c.ShouldBindJSON(&jobData); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "Invalid request", "details": err.Error()})
		return
	}
	err := ac.adminService.CreateJobDrive(jobData)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to create job drive", "details": err.Error()})
		return
	}
	c.JSON(http.StatusOK, gin.H{"message": "Job drive created successfully"})
}

// GetStudents returns all students in the college, with optional filters: department, placedStatus, search
func (ac *AdminController) GetStudents(c *gin.Context) {
	ctx, cancel := context.WithTimeout(c.Request.Context(), 10*time.Second)
	defer cancel()

	// Build base filter for students
	filter := make(map[string]interface{})
	filter["role"] = "student"

	// Optional filters
	if dept := c.Query("department"); dept != "" {
		filter["department"] = dept
	}
	if status := c.Query("placedStatus"); status != "" {
		filter["placedStatus"] = status
	}

	// Search by name or roll
	search := c.Query("search")
	if search != "" {
		filter["$or"] = []map[string]interface{}{
			{"firstName": map[string]interface{}{"$regex": search, "$options": "i"}},
			{"lastName": map[string]interface{}{"$regex": search, "$options": "i"}},
			{"rollNumber": map[string]interface{}{"$regex": search, "$options": "i"}},
			{"email": map[string]interface{}{"$regex": search, "$options": "i"}},
		}
	}

	// Pagination optional
	limit := int64(0)
	page := int64(0)
	if l := c.Query("limit"); l != "" {
		if v, err := strconv.ParseInt(l, 10, 64); err == nil {
			limit = v
		}
	}
	if p := c.Query("page"); p != "" {
		if v, err := strconv.ParseInt(p, 10, 64); err == nil {
			page = v
		}
	}

	// Query users collection
	userCol := ac.adminService.(*services.AdminServiceImpl).UserCollection()
	var cursor *mongo.Cursor
	var err error
	if limit > 0 {
		opts := options.Find().SetLimit(limit).SetSkip(page * limit)
		cursor, err = userCol.Find(ctx, filter, opts)
	} else {
		cursor, err = userCol.Find(ctx, filter)
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to fetch students", "details": err.Error()})
		return
	}
	defer cursor.Close(ctx)

	var rawStudents []bson.M
	if err := cursor.All(ctx, &rawStudents); err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "Failed to decode students", "details": err.Error()})
		return
	}

	// Build response and simple stats
	total := len(rawStudents)
	placed := 0
	shortlisted := 0
	interviewed := 0

	studentsOut := make([]gin.H, 0, total)
	for _, s := range rawStudents {
		ps := "Unplaced"
		if p, ok := s["placedStatus"].(string); ok && p != "" {
			ps = p
		}
		if ps == "Placed" {
			placed++
		}
		// applications-based metrics require querying applications collection; approximate using fields on user if present
		if v, ok := s["shortlistedCount"].(int); ok && v > 0 {
			shortlisted += v
		}
		if v, ok := s["interviewedCount"].(int); ok && v > 0 {
			interviewed += v
		}

		studentsOut = append(studentsOut, gin.H{
			"id":           s["_id"],
			"firstName":    s["firstName"],
			"lastName":     s["lastName"],
			"email":        s["email"],
			"rollNumber":   s["rollNumber"],
			"department":   s["department"],
			"placedStatus": ps,
		})
	}

	// Count companies and applications overall
	companyCount, _ := ac.adminService.(*services.AdminServiceImpl).UserCollection().Database().Collection("companies").CountDocuments(ctx, bson.M{})
	applicationCount, _ := ac.adminService.(*services.AdminServiceImpl).UserCollection().Database().Collection("applications").CountDocuments(ctx, bson.M{})

	c.JSON(http.StatusOK, gin.H{
		"students": studentsOut,
		"statistics": gin.H{
			"totalReturned": total,
			"placed":        placed,
			"shortlisted":   shortlisted,
			"interviewed":   interviewed,
			"companies":     companyCount,
			"applications":  applicationCount,
		},
	})
}
