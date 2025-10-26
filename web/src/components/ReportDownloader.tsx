"use client";

import React, { useTransition } from "react";
import { Loader2, Download } from "lucide-react";
import { jsPDF } from "jspdf";
import autoTable from "jspdf-autotable";
import { getReportData } from "@/app/admin/report/action"; // Import the Server Action

export default function ReportDownloader() {
  const [isPending, startTransition] = useTransition();

  const generatePdf = (data: any) => {
    const doc = new jsPDF();
    const today = new Date().toLocaleDateString();

    const primaryColor: [number, number, number] = [93, 148, 147]; // #5D9493
    const darkColor: [number, number, number] = [33, 70, 78];     // #21464E

    // --- Title ---
    doc.setFont("helvetica", "bold");
    doc.setFontSize(22);
    doc.setTextColor(darkColor[0], darkColor[1], darkColor[2]);
    doc.text("CampusNest Placement Report", 105, 20, { align: "center" });
    doc.setFontSize(12);
    doc.setFont("helvetica", "normal");
    doc.setTextColor(100, 100, 100);
    doc.text(`Generated on: ${today}`, 105, 28, { align: "center" });

    // --- Summary Section ---
    // USES: data.summary
    const summary = data.summary || {};
    doc.setFontSize(16);
    doc.setFont("helvetica", "bold");
    doc.setTextColor(darkColor[0], darkColor[1], darkColor[2]);
    doc.text("Overall Summary", 14, 45);
    autoTable(doc, {
      startY: 50,
      theme: "striped",
      headStyles: { fillColor: primaryColor },
      body: [
        ["Total Students", summary.totalStudents || 0],
        ["Placed Students", summary.placed || 0],
        ["Unplaced Students", summary.unplaced || 0],
        ["Placement Rate", `${(summary.placementRate || 0).toFixed(2)}%`],
      ],
    });

    // --- Department Stats Section ---
    // USES: data.departmentSummary
    const departmentSummary = data.departmentSummary || [];
    const departmentPageY = (doc as any).lastAutoTable.finalY + 15;
    doc.setFontSize(16);
    doc.setFont("helvetica", "bold");
    doc.text("Placement by Department", 14, departmentPageY);
    autoTable(doc, {
      startY: departmentPageY + 5,
      theme: "grid",
      headStyles: { fillColor: primaryColor },
      head: [["Department", "Total", "Placed", "Unplaced", "Rate (%)"]],
      body: departmentSummary.map((dept: any) => [
        dept.department,
        dept.totalStudents,
        dept.placed,
        dept.unplaced,
        (dept.placementRate || 0).toFixed(2),
      ]),
    });

    // --- Top Hiring Companies Section ---
    // USES: data.companyAnalytics.topByDrives
    const topCompanies = data.companyAnalytics?.topByDrives || [];
    const companyPageY = (doc as any).lastAutoTable.finalY + 15;
    doc.setFontSize(16);
    doc.setFont("helvetica", "bold");
    doc.text("Top Companies by Drives", 14, companyPageY);
    autoTable(doc, {
      startY: companyPageY + 5,
      theme: "grid",
      headStyles: { fillColor: primaryColor },
      head: [["Company", "Job Drives"]],
      body: topCompanies.map((company: any) => [
        company.companyName,
        company.jobDriveCount,
      ]),
    });

    // Save the PDF
    doc.save(`CampusNest_Placement_Report_${today.replace(/\//g, "-")}.pdf`);
  };

  // --- Data Fetching & Button Click Handler ---
  const handleDownload = () => {
    startTransition(async () => {
      try {
        const result = await getReportData(); // Calls the Server Action

        if (!result.success || !result.data) {
          throw new Error(result.error || "Failed to get data");
        }
        
        const data = result.data;
        console.log("Report data fetched:", data);
        
        generatePdf(data);

      } catch (error) {
        console.error(error);
        if (error instanceof Error) {
          alert(`Failed to download report: ${error.message}`);
        } else {
          alert("An unknown error occurred. Check console for details.");
        }
      }
    });
  };

  // --- Render Button ---
  return (
    <button
      onClick={handleDownload}
      disabled={isPending}
      className="w-full bg-[#5D9493] hover:bg-[#21464E] text-white font-semibold py-3 px-6 rounded-xl transition-colors duration-200 flex items-center justify-center gap-2"
    >
      {isPending ? (
        <Loader2 className="animate-spin" size={20} />
      ) : (
        <Download size={20} />
      )}
      {isPending ? "Generating..." : "Download Report"}
    </button>
  );
}
