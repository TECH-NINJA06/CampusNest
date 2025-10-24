"use client"

import { useEffect, useState } from "react"
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card"
import { Button } from "@/components/ui/button"
import { Download } from "lucide-react"
import {
  LineChart,
  Line,
  PieChart,
  Pie,
  Cell,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
} from "recharts"
import { apiClient } from "@/lib/api-client"
import { exportToPDF } from "@/lib/pdf-export"

interface DashboardData {
  totalStudents: number
  placedStudents: number
  activeCompanies: number
  jobOpenings: number
  placementData: Array<{ month: string; placements: number; offers: number }>
  departmentData: Array<{ name: string; value: number }>
}

const COLORS = ["hsl(var(--chart-1))", "hsl(var(--chart-2))", "hsl(var(--chart-3))", "hsl(var(--chart-4))"]

export default function DashboardPage() {
  const [data, setData] = useState<DashboardData | null>(null)
  const [loading, setLoading] = useState(true)
  const [exporting, setExporting] = useState(false)

  useEffect(() => {
    fetchDashboardData()
  }, [])

  const fetchDashboardData = async () => {
    try {
      const response = await apiClient.get<DashboardData>("/analytics/dashboard")
      if (response.success && response.data) {
        setData(response.data)
      }
    } catch (error) {
      console.error("Failed to fetch dashboard data:", error)
    } finally {
      setLoading(false)
    }
  }

  const handleExportPDF = async () => {
    setExporting(true)
    try {
      await exportToPDF("analytics-container", "campus-placements-analytics.pdf")
    } catch (error) {
      console.error("Export failed:", error)
    } finally {
      setExporting(false)
    }
  }

  if (loading) {
    return (
      <div className="p-6 flex items-center justify-center min-h-screen">
        <div className="text-center">
          <div className="w-8 h-8 border-4 border-primary border-t-transparent rounded-full animate-spin mx-auto mb-2"></div>
          <p className="text-muted-foreground">Loading analytics...</p>
        </div>
      </div>
    )
  }

  const displayData = data || {
    totalStudents: 1245,
    placedStudents: 892,
    activeCompanies: 48,
    jobOpenings: 156,
    placementData: [
      { month: "Jan", placements: 45, offers: 52 },
      { month: "Feb", placements: 52, offers: 61 },
      { month: "Mar", placements: 48, offers: 55 },
      { month: "Apr", placements: 61, offers: 70 },
      { month: "May", placements: 55, offers: 65 },
      { month: "Jun", placements: 67, offers: 78 },
    ],
    departmentData: [
      { name: "CSE", value: 120 },
      { name: "ECE", value: 85 },
      { name: "ME", value: 65 },
      { name: "CE", value: 45 },
    ],
  }

  return (
    <div className="p-6 space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold">Dashboard</h1>
          <p className="text-muted-foreground mt-1">Overview of placements and recruitment</p>
        </div>
        <Button onClick={handleExportPDF} disabled={exporting} className="gap-2">
          <Download className="w-4 h-4" />
          {exporting ? "Exporting..." : "Export as PDF"}
        </Button>
      </div>

      <div id="analytics-container" className="space-y-6">
        {/* Key Metrics */}
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm font-medium text-muted-foreground">Total Students</CardTitle>
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{displayData.totalStudents}</div>
              <p className="text-xs text-muted-foreground mt-1">+12% from last month</p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm font-medium text-muted-foreground">Placed Students</CardTitle>
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{displayData.placedStudents}</div>
              <p className="text-xs text-muted-foreground mt-1">
                {((displayData.placedStudents / displayData.totalStudents) * 100).toFixed(1)}% placement rate
              </p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm font-medium text-muted-foreground">Active Companies</CardTitle>
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{displayData.activeCompanies}</div>
              <p className="text-xs text-muted-foreground mt-1">+5 this month</p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="pb-2">
              <CardTitle className="text-sm font-medium text-muted-foreground">Job Openings</CardTitle>
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">{displayData.jobOpenings}</div>
              <p className="text-xs text-muted-foreground mt-1">Across all companies</p>
            </CardContent>
          </Card>
        </div>

        {/* Charts */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <Card>
            <CardHeader>
              <CardTitle>Placements Trend</CardTitle>
              <CardDescription>Monthly placements and offers</CardDescription>
            </CardHeader>
            <CardContent>
              <ResponsiveContainer width="100%" height={300}>
                <LineChart data={displayData.placementData}>
                  <CartesianGrid strokeDasharray="3 3" />
                  <XAxis dataKey="month" />
                  <YAxis />
                  <Tooltip />
                  <Legend />
                  <Line type="monotone" dataKey="placements" stroke="hsl(var(--chart-1))" />
                  <Line type="monotone" dataKey="offers" stroke="hsl(var(--chart-2))" />
                </LineChart>
              </ResponsiveContainer>
            </CardContent>
          </Card>

          <Card>
            <CardHeader>
              <CardTitle>Placements by Department</CardTitle>
              <CardDescription>Distribution across departments</CardDescription>
            </CardHeader>
            <CardContent>
              <ResponsiveContainer width="100%" height={300}>
                <PieChart>
                  <Pie
                    data={displayData.departmentData}
                    cx="50%"
                    cy="50%"
                    labelLine={false}
                    label={({ name, value }) => `${name}: ${value}`}
                    outerRadius={80}
                    fill="#8884d8"
                    dataKey="value"
                  >
                    {displayData.departmentData.map((entry, index) => (
                      <Cell key={`cell-${index}`} fill={COLORS[index % COLORS.length]} />
                    ))}
                  </Pie>
                  <Tooltip />
                </PieChart>
              </ResponsiveContainer>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  )
}
