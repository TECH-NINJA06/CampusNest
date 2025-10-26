// components/admin/ReportDownloader.tsx
"use client";

import React, { useState, useTransition } from "react";
import { Loader2, Download } from "lucide-react";
import { jsPDF } from "jspdf";
import autoTable from "jspdf-autotable";

// --- Main Component ---
export default function ReportDownloader() {
  const [isPending, startTransition] = useTransition();

  // --- 1. PDF Generation Logic ---
  const generatePdf = (data: any) => {
    const doc = new jsPDF();
    const today = new Date().toLocaleDateString();

    // Title
    doc.setFont("helvetica", "bold");
    doc.setFontSize(22);
    doc.text("CampusNest Placement Report", 105, 20, { align: "center" });
    doc.setFontSize(12);
    doc.setFont("helvetica", "normal");
    doc.text(`Generated on: ${today}`, 105, 28, { align: "center" });

    // --- Summary Section ---
    doc.setFontSize(16);
    doc.setFont("helvetica", "bold");
    doc.text("Overall Summary", 14, 45);
    autoTable(doc, {
      startY: 50,
      theme: "striped",
      headStyles: { fillColor: [93, 148, 147] }, // Your primaryColor
      body: [
        ["Total Students", data.summary?.totalStudents || 0],
        ["Placed Students", data.summary?.placedStudents || 0],
        ["Unplaced Students", data.summary?.unplacedStudents || 0],
        ["Placement Rate", `${(data.summary?.placementRate || 0).toFixed(2)}%`],
      ],
    });

    // --- Department Stats Section ---
    doc.addPage();
    doc.setFontSize(16);
    doc.setFont("helvetica", "bold");
    doc.text("Placement by Department", 14, 20);
    autoTable(doc, {
      startY: 25,
      theme: "grid",
      headStyles: { fillColor: [93, 148, 147] }, // Your primaryColor
      head: [["Department", "Total", "Placed", "Unplaced", "Rate"]],
      body: data.departments?.map((dept: any) => [
        dept.department,
        dept.total,
        dept.placed,
        dept.unplaced,
        `${(dept.placementRate || 0).toFixed(2)}%`,
      ]) || [],
    });

    // --- Top Hiring Companies Section ---
    doc.addPage();
    doc.setFontSize(16);
    doc.setFont("helvetica", "bold");
    doc.text("Top Hiring Companies", 14, 20);
    autoTable(doc, {
      startY: 25,
      theme: "grid",
      headStyles: { fillColor: [93, 148, 147] },
      head: [["Company", "Hires", "Avg. Salary"]],
      body: data.topCompanies?.map((company: any) => [
        company.name,
        company.hires,
        company.avgSalary || "N/A",
      ]) || [],
    });

    // Save the PDF
    doc.save(`CampusNest_Placement_Report_${today}.pdf`);
  };

  const handleDownload = () => {
    startTransition(async () => {
      try {
        const getTokenFromCookies = (): string | null => {
          if (typeof document === "undefined") return null;
          const match = document.cookie.match(/(?:^|;\s*)token=([^;]+)/);
          return match ? decodeURIComponent(match[1]) : null;
        };

        const token =
          (typeof window !== "undefined" && localStorage.getItem("token")) ||
          getTokenFromCookies();

        if (!token) {
          throw new Error("No auth token found. Please sign in.");
        }
        
        const res = await fetch(
          "https://campusnest-backend-lkue.onrender.com/api/v1/admin/report/export",
          { headers: { Authorization: `Bearer ${token}` } }
        );

        if (!res.ok) {
          throw new Error("Failed to fetch report data");
        }
        
        const data = await res.json();
        console.log("Report data fetched:", data);
        
        generatePdf(data);

      } catch (error) {
        console.error(error);
        alert("Failed to download report. Check console for details.");
      }
    });
  };

  return (
    <button
      onClick={handleDownload}
      disabled={isPending}
      className="w-full flex justify-center items-center gap-2 py-3 px-4 border border-transparent rounded-lg shadow-sm text-lg font-bold text-white bg-primary hover:bg-dark focus:outline-none disabled:bg-gray transition-all"
    >
      {isPending ? (
        <Loader2 className="animate-spin" size={24} />
      ) : (
        <Download size={24} />
      )}
      {isPending ? "Generating..." : "Download PDF Report"}
    </button>
  );
}