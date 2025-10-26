"use client";

import React, { useTransition } from "react";
import { Loader2, Download, FileText, Users, Calendar } from "lucide-react";
import { jsPDF } from "jspdf";
import autoTable from "jspdf-autotable";
import { getReportData } from "@/app/admin/report/action";

export function ReportDownloader() {
  const [isPending, startTransition] = useTransition();

  const generatePdf = (data: any) => {
    const doc = new jsPDF();
    const today = new Date().toLocaleDateString();
    const primaryColor = [93, 148, 147];
    const darkColor = [33, 70, 78];

    // Title
    doc.setFont("helvetica", "bold");
    doc.setFontSize(22);
    doc.setTextColor(darkColor[0], darkColor[1], darkColor[2]);
    doc.text("CampusNest Placement Report", 105, 20, { align: "center" });
    doc.setFontSize(12);
    doc.setFont("helvetica", "normal");
    doc.setTextColor(100, 100, 100);
    doc.text(`Generated on: ${today}`, 105, 28, { align: "center" });

    // --- Summary Section ---
    doc.setFontSize(16);
    doc.setFont("helvetica", "bold");
    doc.setTextColor(darkColor[0], darkColor[1], darkColor[2]);
    doc.text("Overall Summary", 14, 45);
    autoTable(doc, {
      startY: 50,
      theme: "striped",
      headStyles: { fillColor: primaryColor },
      body: [
        ["Total Students", data.summary?.totalStudents || 0],
        ["Placed Students", data.summary?.placedStudents || 0],
        ["Unplaced Students", data.summary?.unplacedStudents || 0],
        ["Placement Rate", `${(data.summary?.placementRate || 0).toFixed(2)}%`],
      ],
    });

    // --- Department Stats Section ---
    const departmentPageY = (doc as any).lastAutoTable.finalY + 15;
    doc.setFontSize(16);
    doc.setFont("helvetica", "bold");
    doc.text("Placement by Department", 14, departmentPageY);
    autoTable(doc, {
      startY: departmentPageY + 5,
      theme: "grid",
      headStyles: { fillColor: primaryColor },
      head: [["Department", "Total", "Placed", "Unplaced", "Rate (%)"]],
      body:
        data.departments?.map((dept: any) => [
          dept.department,
          dept.totalStudents,
          dept.placed,
          dept.unplaced,
          (dept.placementRate || 0).toFixed(2),
        ]) || [],
    });

    // --- Top Hiring Companies Section ---
    const companyPageY = (doc as any).lastAutoTable.finalY + 15;
    doc.setFontSize(16);
    doc.setFont("helvetica", "bold");
    doc.text("Top Hiring Companies", 14, companyPageY);
    autoTable(doc, {
      startY: companyPageY + 5,
      theme: "grid",
      headStyles: { fillColor: primaryColor },
      head: [["Company", "Hires", "Avg. Salary"]],
      body:
        data.topCompanies?.map((company: any) => [
          company.name,
          company.hires,
          company.avgSalary || "N/A",
        ]) || [],
    });

    // Save the PDF
    doc.save(`CampusNest_Placement_Report_${today.replace(/\//g, "-")}.pdf`);
  };

  // --- 2. Data Fetching & Button Click Handler ---
  const handleDownload = () => {
    startTransition(async () => {
      try {
        // 1. Call the Server Action
        const result = await getReportData();

        if (!result.success || !result.data) {
          throw new Error(result.error || "Failed to get data");
        }
        
        const data = result.data;
        console.log("Report data fetched:", data);
        
        // 2. Generate the PDF with the fetched data
        generatePdf(data);

      } catch (error) {
        console.error(error);
        alert("Failed to download report. Check console for details.");
      }
    });
  };

  return (
    <button
      className="w-full bg-teal-600 hover:bg-teal-700 text-white font-semibold py-3 px-6 rounded-xl transition-colors duration-200 flex items-center justify-center gap-2"
      onClick={handleDownload}
    >
      <Download size={20} />
      Download Report
    </button>
  );
}

export default function ReportPage() {
  return (
    <div className="flex flex-col gap-6 p-6 max-w-5xl mx-auto">
      <div className="mb-2">
        <h1 className="text-3xl font-bold text-gray-800">Export Reports</h1>
        <p className="text-gray-500 mt-2">
          Generate and download comprehensive placement reports
        </p>
      </div>

      <div className="bg-white p-8 rounded-2xl shadow-sm border border-gray-100">
        <div className="flex items-start gap-4 mb-6">
          <div className="p-4 rounded-xl bg-teal-50 text-teal-600">
            <FileText size={28} />
          </div>
          <div className="flex-1">
            <h2 className="text-2xl font-bold text-gray-800">
              Placement Report
            </h2>
            <p className="text-gray-600 mt-2 leading-relaxed">
              Generate a comprehensive PDF report with complete placement
              statistics, department-wise analysis, and company details.
            </p>
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-3 gap-4 my-6">
          <div className="bg-gray-50 rounded-xl p-4 border border-gray-100">
            <div className="flex items-center gap-3">
              <div className="p-2 rounded-lg bg-teal-100 text-teal-600">
                <Users size={20} />
              </div>
              <div>
                <p className="text-sm text-gray-500">Includes</p>
                <p className="font-semibold text-gray-800">All Departments</p>
              </div>
            </div>
          </div>

          <div className="bg-gray-50 rounded-xl p-4 border border-gray-100">
            <div className="flex items-center gap-3">
              <div className="p-2 rounded-lg bg-teal-100 text-teal-600">
                <FileText size={20} />
              </div>
              <div>
                <p className="text-sm text-gray-500">Format</p>
                <p className="font-semibold text-gray-800">PDF Document</p>
              </div>
            </div>
          </div>

          <div className="bg-gray-50 rounded-xl p-4 border border-gray-100">
            <div className="flex items-center gap-3">
              <div className="p-2 rounded-lg bg-teal-100 text-teal-600">
                <Calendar size={20} />
              </div>
              <div>
                <p className="text-sm text-gray-500">Period</p>
                <p className="font-semibold text-gray-800">Current Year</p>
              </div>
            </div>
          </div>
        </div>

        <div className="bg-teal-50 border border-teal-100 rounded-xl p-4 mb-6">
          <h3 className="font-semibold text-gray-800 mb-2">Report Contents</h3>
          <ul className="space-y-2 text-sm text-gray-700">
            <li className="flex items-center gap-2">
              <div className="w-1.5 h-1.5 rounded-full bg-teal-600"></div>
              Department-wise placement statistics and trends
            </li>
            <li className="flex items-center gap-2">
              <div className="w-1.5 h-1.5 rounded-full bg-teal-600"></div>
              Complete list of recruiting companies
            </li>
            <li className="flex items-center gap-2">
              <div className="w-1.5 h-1.5 rounded-full bg-teal-600"></div>
              Student placement details and salary packages
            </li>
            <li className="flex items-center gap-2">
              <div className="w-1.5 h-1.5 rounded-full bg-teal-600"></div>
              Visual charts and comparative analysis
            </li>
          </ul>
        </div>

        <ReportDownloader />

        <p className="text-xs text-gray-500 text-center mt-4">
          The report will be downloaded as a PDF file to your device
        </p>
      </div>
    </div>
  );
}
