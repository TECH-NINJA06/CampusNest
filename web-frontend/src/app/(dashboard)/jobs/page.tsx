"use client"

import type React from "react"

import { useEffect, useState } from "react"
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Plus, Trash2, Search } from "lucide-react"
import { apiClient } from "@/lib/api-client"
import { AlertCircle, CheckCircle } from "lucide-react"

interface JobDrive {
  id: string
  company: string
  position: string
  salary: number
  positions: number
  description: string
  status: "live" | "closed" | "upcoming"
  deadline: string
  createdAt: string
}

export default function JobsPage() {
  const [jobs, setJobs] = useState<JobDrive[]>([])
  const [filteredJobs, setFilteredJobs] = useState<JobDrive[]>([])
  const [loading, setLoading] = useState(true)
  const [showForm, setShowForm] = useState(false)
  const [searchQuery, setSearchQuery] = useState("")
  const [filterStatus, setFilterStatus] = useState<"all" | "live" | "closed" | "upcoming">("all")
  const [formData, setFormData] = useState({
    company: "",
    position: "",
    salary: "",
    positions: "",
    description: "",
    deadline: "",
  })
  const [submitting, setSubmitting] = useState(false)
  const [message, setMessage] = useState<{ type: "success" | "error"; text: string } | null>(null)

  useEffect(() => {
    fetchJobs()
  }, [])

  useEffect(() => {
    let filtered = jobs
    if (filterStatus !== "all") {
      filtered = filtered.filter((job) => job.status === filterStatus)
    }
    if (searchQuery) {
      filtered = filtered.filter(
        (job) =>
          job.company.toLowerCase().includes(searchQuery.toLowerCase()) ||
          job.position.toLowerCase().includes(searchQuery.toLowerCase()),
      )
    }
    setFilteredJobs(filtered)
  }, [jobs, filterStatus, searchQuery])

  const fetchJobs = async () => {
    try {
      const response = await apiClient.get<{ jobs: JobDrive[] }>("/jobs")
      if (response.success && response.data) {
        setJobs(response.data.jobs)
      }
    } catch (error) {
      console.error("Failed to fetch jobs:", error)
    } finally {
      setLoading(false)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setSubmitting(true)
    setMessage(null)

    try {
      const response = await apiClient.post<JobDrive>("/jobs", {
        company: formData.company,
        position: formData.position,
        salary: Number.parseFloat(formData.salary),
        positions: Number.parseInt(formData.positions),
        description: formData.description,
        deadline: formData.deadline,
      })

      if (response.success) {
        setMessage({ type: "success", text: "Job drive created successfully" })
        setFormData({
          company: "",
          position: "",
          salary: "",
          positions: "",
          description: "",
          deadline: "",
        })
        setShowForm(false)
        fetchJobs()
      } else {
        setMessage({ type: "error", text: response.error || "Failed to create job drive" })
      }
    } catch (error) {
      setMessage({ type: "error", text: "An error occurred" })
    } finally {
      setSubmitting(false)
    }
  }

  const handleDeleteJob = async (jobId: string) => {
    if (!confirm("Are you sure you want to delete this job drive?")) return

    try {
      const response = await apiClient.delete(`/jobs/${jobId}`)
      if (response.success) {
        setMessage({ type: "success", text: "Job drive deleted successfully" })
        fetchJobs()
      } else {
        setMessage({ type: "error", text: "Failed to delete job drive" })
      }
    } catch (error) {
      setMessage({ type: "error", text: "An error occurred" })
    }
  }

  const getStatusBadgeColor = (status: string) => {
    switch (status) {
      case "live":
        return "bg-green-100 text-green-700"
      case "closed":
        return "bg-gray-100 text-gray-700"
      case "upcoming":
        return "bg-blue-100 text-blue-700"
      default:
        return "bg-gray-100 text-gray-700"
    }
  }

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl font-bold text-foreground">Jobs Management</h1>
        <p className="text-muted-foreground mt-1">Manage job postings and recruitment drives</p>
      </div>

      {message && (
        <div
          className={`flex items-center gap-2 p-3 rounded-lg ${
            message.type === "success" ? "bg-green-500/10 text-green-700" : "bg-destructive/10 text-destructive"
          }`}
        >
          {message.type === "success" ? <CheckCircle className="w-4 h-4" /> : <AlertCircle className="w-4 h-4" />}
          <span className="text-sm">{message.text}</span>
        </div>
      )}

      <Card className="bg-white">
        <CardContent className="pt-6">
          <div className="space-y-4">
            <div className="relative">
              <Search className="absolute left-3 top-3 w-5 h-5 text-muted-foreground" />
              <Input
                placeholder="Search by role or company..."
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                className="pl-10 bg-white"
              />
            </div>

            <div className="flex gap-2 flex-wrap">
              {["all", "live", "upcoming", "closed"].map((status) => (
                <button
                  key={status}
                  onClick={() => setFilterStatus(status as typeof filterStatus)}
                  className={`px-4 py-2 rounded-full text-sm font-medium transition-colors ${
                    filterStatus === status
                      ? "bg-primary text-primary-foreground"
                      : "bg-white text-foreground border border-border hover:bg-secondary"
                  }`}
                >
                  {status.charAt(0).toUpperCase() + status.slice(1)} Drives
                </button>
              ))}
            </div>
          </div>
        </CardContent>
      </Card>

      {showForm && (
        <Card className="bg-white">
          <CardHeader>
            <CardTitle>Create New Job Drive</CardTitle>
          </CardHeader>
          <CardContent>
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="text-sm font-medium">Company</label>
                  <Input
                    placeholder="Select company"
                    value={formData.company}
                    onChange={(e) => setFormData({ ...formData, company: e.target.value })}
                    required
                  />
                </div>
                <div>
                  <label className="text-sm font-medium">Position</label>
                  <Input
                    placeholder="e.g., Software Engineer"
                    value={formData.position}
                    onChange={(e) => setFormData({ ...formData, position: e.target.value })}
                    required
                  />
                </div>
              </div>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                <div>
                  <label className="text-sm font-medium">Salary (LPA)</label>
                  <Input
                    type="number"
                    step="0.1"
                    placeholder="e.g., 8.5"
                    value={formData.salary}
                    onChange={(e) => setFormData({ ...formData, salary: e.target.value })}
                    required
                  />
                </div>
                <div>
                  <label className="text-sm font-medium">Number of Positions</label>
                  <Input
                    type="number"
                    placeholder="e.g., 10"
                    value={formData.positions}
                    onChange={(e) => setFormData({ ...formData, positions: e.target.value })}
                    required
                  />
                </div>
              </div>
              <div>
                <label className="text-sm font-medium">Deadline</label>
                <Input
                  type="date"
                  value={formData.deadline}
                  onChange={(e) => setFormData({ ...formData, deadline: e.target.value })}
                  required
                />
              </div>
              <div>
                <label className="text-sm font-medium">Job Description</label>
                <textarea
                  className="w-full p-2 border border-input rounded-md bg-background text-foreground"
                  rows={4}
                  placeholder="Enter job description"
                  value={formData.description}
                  onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                  required
                />
              </div>
              <div className="flex gap-2 justify-end">
                <Button variant="outline" onClick={() => setShowForm(false)}>
                  Cancel
                </Button>
                <Button type="submit" disabled={submitting}>
                  {submitting ? "Creating..." : "Create Drive"}
                </Button>
              </div>
            </form>
          </CardContent>
        </Card>
      )}

      <div className="space-y-3">
        {loading ? (
          <Card className="bg-white">
            <CardContent className="py-8 text-center">
              <div className="w-8 h-8 border-4 border-primary border-t-transparent rounded-full animate-spin mx-auto mb-2"></div>
              <p className="text-muted-foreground">Loading job drives...</p>
            </CardContent>
          </Card>
        ) : filteredJobs.length === 0 ? (
          <Card className="bg-white">
            <CardContent className="py-8 text-center text-muted-foreground">
              No job drives found. Click "Create Drive" to get started.
            </CardContent>
          </Card>
        ) : (
          filteredJobs.map((job) => (
            <Card key={job.id} className="bg-white hover:shadow-md transition-shadow">
              <CardContent className="pt-6">
                <div className="flex items-start justify-between">
                  <div className="flex items-start gap-4 flex-1">
                    <div className="w-12 h-12 bg-primary/10 rounded-lg flex items-center justify-center flex-shrink-0">
                      <span className="text-sm font-bold text-primary">{job.company.charAt(0)}</span>
                    </div>
                    <div className="flex-1">
                      <h3 className="font-semibold text-foreground">{job.company}</h3>
                      <p className="text-sm text-muted-foreground">{job.position}</p>
                      <p className="text-xs text-muted-foreground mt-1">
                        Deadline: {new Date(job.deadline).toLocaleDateString()}
                      </p>
                    </div>
                  </div>
                  <div className="flex items-center gap-3">
                    <span className={`px-3 py-1 rounded-full text-xs font-medium ${getStatusBadgeColor(job.status)}`}>
                      {job.status.charAt(0).toUpperCase() + job.status.slice(1)}
                    </span>
                    <Button
                      variant="ghost"
                      size="sm"
                      onClick={() => handleDeleteJob(job.id)}
                      className="text-destructive hover:text-destructive hover:bg-destructive/10"
                    >
                      <Trash2 className="w-4 h-4" />
                    </Button>
                  </div>
                </div>
              </CardContent>
            </Card>
          ))
        )}
      </div>

      {!showForm && (
        <div className="fixed bottom-6 right-6">
          <Button
            onClick={() => setShowForm(true)}
            size="lg"
            className="rounded-full w-14 h-14 flex items-center justify-center shadow-lg hover:shadow-xl transition-shadow"
          >
            <Plus className="w-6 h-6" />
          </Button>
        </div>
      )}
    </div>
  )
}
