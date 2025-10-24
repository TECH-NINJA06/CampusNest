"use client"

import type React from "react"
import { useState } from "react"
import { Upload, AlertCircle, CheckCircle } from "lucide-react"
import { Button } from "@/components/ui/button"
import { uploadToCloudinary } from "@/lib/cloudinary"

interface CSVUploadProps {
  onUploadSuccess: (url: string) => void
  onUploadError: (error: string) => void
}

export function CSVUpload({ onUploadSuccess, onUploadError }: CSVUploadProps) {
  const [isDragging, setIsDragging] = useState(false)
  const [uploading, setUploading] = useState(false)
  const [uploadStatus, setUploadStatus] = useState<"idle" | "success" | "error">("idle")

  const handleDragOver = (e: React.DragEvent) => {
    e.preventDefault()
    setIsDragging(true)
  }

  const handleDragLeave = () => {
    setIsDragging(false)
  }

  const handleDrop = async (e: React.DragEvent) => {
    e.preventDefault()
    setIsDragging(false)

    const files = e.dataTransfer.files
    if (files.length > 0) {
      await uploadFile(files[0])
    }
  }

  const handleFileSelect = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = e.currentTarget.files
    if (files && files.length > 0) {
      await uploadFile(files[0])
    }
  }

  const uploadFile = async (file: File) => {
    if (!file.name.endsWith(".csv")) {
      onUploadError("Please upload a CSV file")
      setUploadStatus("error")
      return
    }

    setUploading(true)
    setUploadStatus("idle")

    try {
      const url = await uploadToCloudinary(file)
      setUploadStatus("success")
      onUploadSuccess(url)
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : "Upload failed"
      onUploadError(errorMessage)
      setUploadStatus("error")
    } finally {
      setUploading(false)
    }
  }

  return (
    <div className="space-y-4">
      <div
        onDragOver={handleDragOver}
        onDragLeave={handleDragLeave}
        onDrop={handleDrop}
        className={`border-2 border-dashed rounded-lg p-8 text-center transition-colors ${
          isDragging ? "border-primary bg-primary/5" : "border-border"
        }`}
      >
        <Upload className="w-8 h-8 mx-auto mb-2 text-muted-foreground" />
        <p className="text-sm font-medium">Drag and drop your CSV file here</p>
        <p className="text-xs text-muted-foreground mt-1">or</p>
        <label className="inline-block mt-2">
          <Button variant="outline" size="sm" asChild>
            <span>Browse Files</span>
          </Button>
          <input type="file" accept=".csv" onChange={handleFileSelect} disabled={uploading} className="hidden" />
        </label>
      </div>

      {uploadStatus === "success" && (
        <div className="flex items-center gap-2 p-3 bg-green-500/10 text-green-700 rounded-lg">
          <CheckCircle className="w-4 h-4" />
          <span className="text-sm">File uploaded successfully</span>
        </div>
      )}

      {uploadStatus === "error" && (
        <div className="flex items-center gap-2 p-3 bg-destructive/10 text-destructive rounded-lg">
          <AlertCircle className="w-4 h-4" />
          <span className="text-sm">Upload failed. Please try again.</span>
        </div>
      )}

      {uploading && (
        <div className="flex items-center gap-2 p-3 bg-blue-500/10 text-blue-700 rounded-lg">
          <div className="w-4 h-4 border-2 border-blue-700 border-t-transparent rounded-full animate-spin" />
          <span className="text-sm">Uploading...</span>
        </div>
      )}
    </div>
  )
}
