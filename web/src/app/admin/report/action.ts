// app/admin/report/actions.ts
"use server";

import { cookies } from "next/headers";

// This Server Action will be called by your client component
export async function getReportData() {
  try {
    const token = (await cookies()).get("auth_token")?.value;

    if (!token) {
      throw new Error("Authentication token not found.");
    }

    const res = await fetch(
      "https://campusnest-backend-lkue.onrender.com/api/v1/admin/report/export",
      { headers: { Authorization: `Bearer ${token}` } }
    );

    if (!res.ok) {
      throw new Error("Failed to fetch report data from API");
    }

    const data = await res.json();
    console.log(data)
    return { success: true, data: data };

  } catch (error) {
    console.error("Error in getReportData action:", error);
    if (error instanceof Error) {
      return { success: false, error: error.message };
    }
    return { success: false, error: "An unknown error occurred" };
  }
}