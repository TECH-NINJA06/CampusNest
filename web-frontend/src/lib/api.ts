const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8080"

export async function apiCall(endpoint: string, options: RequestInit = {}) {
  const token = typeof window !== "undefined" ? localStorage.getItem("token") : null

  const headers = new Headers(options.headers)

  if (!headers.has("Content-Type")) {
    headers.set("Content-Type", "application/json")
  }

  if (token) {
    headers.set("Authorization", `Bearer ${token}`)
  }

  const response = await fetch(`${API_BASE_URL}${endpoint}`, {
    ...options,
    headers,
  })

  if (!response.ok) {
    throw new Error(`API error: ${response.statusText}`)
  }

  return response.json()
}

export const api = {
  // Auth
  login: (email: string, password: string) =>
    apiCall("/auth/login", {
      method: "POST",
      body: JSON.stringify({ email, password }),
    }),

  // Companies
  getCompanies: () => apiCall("/admin/companies"),
  addCompany: (data: any) => apiCall("/admin/companies", { method: "POST", body: JSON.stringify(data) }),

  // Students
  getStudents: () => apiCall("/admin/students"),
  addStudent: (data: any) => apiCall("/admin/students", { method: "POST", body: JSON.stringify(data) }),
  bulkUploadStudents: (csvUrl: string) =>
    apiCall("/students/bulk", { method: "POST", body: JSON.stringify({ csvUrl }) }),

  // Jobs
  getJobs: () => apiCall("/jobs"),
  createJobDrive: (data: any) => apiCall("/jobs", { method: "POST", body: JSON.stringify(data) }),

  // Analytics
  getAnalytics: () => apiCall("/analytics"),
}
