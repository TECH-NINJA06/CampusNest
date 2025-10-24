"use client"

import { useEffect, useState } from "react"
import { Bell, Settings, User } from "lucide-react"
import { Button } from "@/components/ui/button"

export function Header() {
  const [adminName, setAdminName] = useState("TPO Admin")

  useEffect(() => {
    // Get admin name from localStorage or API
    const name = localStorage.getItem("adminName") || "TPO Admin"
    setAdminName(name)
  }, [])

  return (
    <header className="h-16 bg-card border-b border-border flex items-center justify-between px-6">
      <div>
        <h2 className="text-lg font-semibold">Welcome back, {adminName}</h2>
      </div>

      <div className="flex items-center gap-4">
        <Button variant="ghost" size="icon">
          <Bell className="w-5 h-5" />
        </Button>
        <Button variant="ghost" size="icon">
          <Settings className="w-5 h-5" />
        </Button>
        <Button variant="ghost" size="icon">
          <User className="w-5 h-5" />
        </Button>
      </div>
    </header>
  )
}
