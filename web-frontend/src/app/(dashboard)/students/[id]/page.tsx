"use client"

import { useEffect, useState } from "react"
import { useParams, useRouter } from "next/navigation"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { ArrowLeft, Mail, Phone, BookOpen, Briefcase } from "lucide-react"
import { apiClient } from "@/lib/api-client"

interface StudentProfile {
  id: string
  name: string
  rollNumber: string
  email: string
  phone?: string
  department: string
  cgpa?: number
  placed: boolean
  placedCompany?: string
  placedPosition?: string
  placedSalary?: number
  skills?: string[]
  resume?: string
  createdAt: string
}

export default function StudentProfilePage() {
  const params = useParams()
  const router = useRouter()
  const [student, setStudent] = useState<StudentProfile | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    fetchStudentProfile()
  }, [params.id])

  const fetchStudentProfile = async () => {
    try {
      const response = await apiClient.get<StudentProfile>(`/students/${params.id}`)
      if (response.success && response.data) {
        setStudent(response.data)
      }
    } catch (error) {
      console.error("Failed to fetch student profile:", error)
    } finally {
      setLoading(false)
    }
  }

  if (loading) {
    return (
      <div className="p-6 flex items-center justify-center min-h-screen">
        <div className="text-center">
          <div className="w-8 h-8 border-4 border-primary border-t-transparent rounded-full animate-spin mx-auto mb-2"></div>
          <p className="text-muted-foreground">Loading profile...</p>
        </div>
      </div>
    )
  }

  if (!student) {
    return (
      <div className="p-6">
        <Button onClick={() => router.back()} variant="outline" className="gap-2 mb-4">
          <ArrowLeft className="w-4 h-4" />
          Back
        </Button>
        <Card>
          <CardContent className="pt-6">
            <p className="text-center text-muted-foreground">Student not found</p>
          </CardContent>
        </Card>
      </div>
    )
  }

  return (
    <div className="p-6 space-y-6">
      <Button onClick={() => router.back()} variant="outline" className="gap-2">
        <ArrowLeft className="w-4 h-4" />
        Back to Students
      </Button>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Main Profile Card */}
        <div className="lg:col-span-2 space-y-6">
          <Card>
            <CardHeader>
              <CardTitle className="text-2xl">{student.name}</CardTitle>
              <CardDescription>{student.rollNumber}</CardDescription>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="grid grid-cols-2 gap-4">
                <div>
                  <p className="text-sm text-muted-foreground">Department</p>
                  <p className="font-medium">{student.department}</p>
                </div>
                <div>
                  <p className="text-sm text-muted-foreground">CGPA</p>
                  <p className="font-medium">{student.cgpa || "N/A"}</p>
                </div>
              </div>

              <div className="space-y-2">
                <div className="flex items-center gap-2 text-sm">
                  <Mail className="w-4 h-4 text-muted-foreground" />
                  <a href={`mailto:${student.email}`} className="text-primary hover:underline">
                    {student.email}
                  </a>
                </div>
                {student.phone && (
                  <div className="flex items-center gap-2 text-sm">
                    <Phone className="w-4 h-4 text-muted-foreground" />
                    <a href={`tel:${student.phone}`} className="text-primary hover:underline">
                      {student.phone}
                    </a>
                  </div>
                )}
              </div>
            </CardContent>
          </Card>

          {/* Placement Status */}
          <Card>
            <CardHeader>
              <CardTitle className="flex items-center gap-2">
                <Briefcase className="w-5 h-5" />
                Placement Status
              </CardTitle>
            </CardHeader>
            <CardContent>
              {student.placed ? (
                <div className="space-y-4">
                  <div className="p-4 bg-green-500/10 rounded-lg border border-green-500/20">
                    <p className="text-sm font-medium text-green-700">Placed</p>
                  </div>
                  <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                    <div>
                      <p className="text-sm text-muted-foreground">Company</p>
                      <p className="font-medium">{student.placedCompany}</p>
                    </div>
                    <div>
                      <p className="text-sm text-muted-foreground">Position</p>
                      <p className="font-medium">{student.placedPosition}</p>
                    </div>
                    <div>
                      <p className="text-sm text-muted-foreground">Salary (LPA)</p>
                      <p className="font-medium">{student.placedSalary}</p>
                    </div>
                  </div>
                </div>
              ) : (
                <div className="p-4 bg-yellow-500/10 rounded-lg border border-yellow-500/20">
                  <p className="text-sm font-medium text-yellow-700">Not Placed</p>
                </div>
              )}
            </CardContent>
          </Card>

          {/* Skills */}
          {student.skills && student.skills.length > 0 && (
            <Card>
              <CardHeader>
                <CardTitle className="flex items-center gap-2">
                  <BookOpen className="w-5 h-5" />
                  Skills
                </CardTitle>
              </CardHeader>
              <CardContent>
                <div className="flex flex-wrap gap-2">
                  {student.skills.map((skill, index) => (
                    <span key={index} className="px-3 py-1 bg-primary/10 text-primary rounded-full text-sm font-medium">
                      {skill}
                    </span>
                  ))}
                </div>
              </CardContent>
            </Card>
          )}
        </div>

        {/* Sidebar */}
        <div className="space-y-6">
          <Card>
            <CardHeader>
              <CardTitle className="text-sm">Quick Info</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div>
                <p className="text-xs text-muted-foreground uppercase">Joined</p>
                <p className="text-sm font-medium">{new Date(student.createdAt).toLocaleDateString()}</p>
              </div>
              <div>
                <p className="text-xs text-muted-foreground uppercase">Status</p>
                <p className={`text-sm font-medium ${student.placed ? "text-green-600" : "text-yellow-600"}`}>
                  {student.placed ? "Placed" : "Pending"}
                </p>
              </div>
            </CardContent>
          </Card>

          {student.resume && (
            <Card>
              <CardHeader>
                <CardTitle className="text-sm">Resume</CardTitle>
              </CardHeader>
              <CardContent>
                <Button asChild className="w-full">
                  <a href={student.resume} target="_blank" rel="noopener noreferrer">
                    Download Resume
                  </a>
                </Button>
              </CardContent>
            </Card>
          )}
        </div>
      </div>
    </div>
  )
}
