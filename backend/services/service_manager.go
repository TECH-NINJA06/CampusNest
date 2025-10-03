package services

import (
	"go.mongodb.org/mongo-driver/mongo"
)

// ServiceManager holds all services and provides centralized management
type ServiceManager struct {
	AuthService      AuthService
	UserService      UserService
	StudentService   StudentService
	TPOService       TPOService
	JobService       JobService
	DashboardService DashboardService
	CompanyService   CompanyService
}

// NewServiceManager creates and initializes all services
func NewServiceManager(db *mongo.Database) *ServiceManager {
	return &ServiceManager{
		AuthService:      NewAuthService(db),
		UserService:      NewUserService(db),
		StudentService:   NewStudentService(db),
		TPOService:       NewTPOService(db),
		JobService:       NewJobService(db),
		DashboardService: NewDashboardService(db),
		CompanyService:   NewCompanyService(db),
	}
}

// GetAuthService returns the auth service instance
func (sm *ServiceManager) GetAuthService() AuthService {
	return sm.AuthService
}

// GetUserService returns the user service instance
func (sm *ServiceManager) GetUserService() UserService {
	return sm.UserService
}

// GetStudentService returns the student service instance
func (sm *ServiceManager) GetStudentService() StudentService {
	return sm.StudentService
}

// GetTPOService returns the TPO service instance
func (sm *ServiceManager) GetTPOService() TPOService {
	return sm.TPOService
}

// GetJobService returns the job service instance
func (sm *ServiceManager) GetJobService() JobService {
	return sm.JobService
}

// GetDashboardService returns the dashboard service instance
func (sm *ServiceManager) GetDashboardService() DashboardService {
	return sm.DashboardService
}

// GetCompanyService returns the company service instance
func (sm *ServiceManager) GetCompanyService() CompanyService {
	return sm.CompanyService
}
