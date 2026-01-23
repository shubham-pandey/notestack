import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from "https://esm.sh/@supabase/supabase-js@2"

const supabaseUrl = Deno.env.get("SUPABASE_URL") || ""
const supabaseKey = Deno.env.get("SERVICE_ROLE_KEY") || ""

const supabase = createClient(supabaseUrl, supabaseKey)

interface Circular {
  title: string
  description: string
  pdf_url: string
  issue_date: string
  department?: string | null
}

// Parse HTML and extract circulars from AKTU website
async function fetchAktuCirculars(): Promise<Circular[]> {
  try {
    console.log("[AKTU Sync] Fetching AKTU website...")
    
    const response = await fetch(
      "https://erp.aktu.ac.in/Webpages/Public/Circular/frmCircularForWebsite.aspx"
    )
    
    if (!response.ok) {
      throw new Error(`Failed to fetch: ${response.status}`)
    }
    
    const html = await response.text()
    console.log("[AKTU Sync] HTML fetched, parsing...")
    
    // Simple HTML parsing for the circular table
    const circulars: Circular[] = []
    
    // Find table rows - this is a simple regex-based approach
    // In production, consider using a proper HTML parser library
    const tableRegex = /<tr[^>]*>[\s\S]*?<\/tr>/g
    const rows = html.match(tableRegex) || []
    
    console.log(`[AKTU Sync] Found ${rows.length} table rows`)
    
    for (let i = 1; i < rows.length; i++) {
      const row = rows[i]
      
      // Extract cells
      const cellRegex = /<td[^>]*>([\s\S]*?)<\/td>/g
      const cells: string[] = []
      let match
      
      while ((match = cellRegex.exec(row)) !== null) {
        // Strip HTML tags and trim
        const text = match[1]
          .replace(/<[^>]*>/g, "")
          .replace(/&nbsp;/g, " ")
          .trim()
        cells.push(text)
      }
      
      if (cells.length < 4) continue
      
      try {
        const title = cells[1] || ""
        const issueDate = cells[2] || ""
        const description = cells[3] || title
        
        // Find PDF link
        let pdfUrl = ""
        const linkMatch = row.match(/href=["']([^"']*pdf[^"']*)["']/i)
        if (linkMatch) {
          pdfUrl = linkMatch[1]
          if (!pdfUrl.startsWith("http")) {
            pdfUrl = `https://erp.aktu.ac.in${pdfUrl}`
          }
        }
        
        if (title.length > 0) {
          const circular: Circular = {
            title,
            description,
            pdf_url: pdfUrl,
            issue_date: parseDate(issueDate),
            department: extractDepartment(title),
          }
          
          circulars.push(circular)
          console.log(`[AKTU Sync] Parsed: ${title}`)
        }
      } catch (e) {
        console.warn(`[AKTU Sync] Error parsing row: ${e}`)
      }
    }
    
    console.log(`[AKTU Sync] Total circulars parsed: ${circulars.length}`)
    return circulars
  } catch (error) {
    console.error(`[AKTU Sync] Error fetching circulars: ${error}`)
    throw error
  }
}

// Parse date from various formats
function parseDate(dateStr: string): string {
  try {
    // Try common Indian date formats: DD-MM-YYYY, DD/MM/YYYY, DD MMM YYYY
    dateStr = dateStr.trim()
    
    let date: Date | null = null
    
    // Try DD-MM-YYYY
    if (dateStr.match(/^\d{1,2}-\d{1,2}-\d{4}$/)) {
      const [d, m, y] = dateStr.split("-")
      date = new Date(parseInt(y), parseInt(m) - 1, parseInt(d))
    }
    // Try DD/MM/YYYY
    else if (dateStr.match(/^\d{1,2}\/\d{1,2}\/\d{4}$/)) {
      const [d, m, y] = dateStr.split("/")
      date = new Date(parseInt(y), parseInt(m) - 1, parseInt(d))
    }
    // Try ISO format
    else {
      date = new Date(dateStr)
    }
    
    if (isNaN(date.getTime())) {
      throw new Error("Invalid date")
    }
    
    // Return as YYYY-MM-DD
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, "0")
    const day = String(date.getDate()).padStart(2, "0")
    return `${year}-${month}-${day}`
  } catch (e) {
    console.warn(`[AKTU Sync] Could not parse date "${dateStr}", using today`)
    const today = new Date()
    const year = today.getFullYear()
    const month = String(today.getMonth() + 1).padStart(2, "0")
    const day = String(today.getDate()).padStart(2, "0")
    return `${year}-${month}-${day}`
  }
}

// Extract department from title
function extractDepartment(title: string): string | null {
  title = title.toLowerCase()
  
  if (title.includes("exam") || title.includes("schedule")) return "Academics"
  if (title.includes("admission") || title.includes("apply")) return "Admissions"
  if (title.includes("fee") || title.includes("payment")) return "Finance"
  if (title.includes("hostel")) return "Hostel"
  if (title.includes("placement") || title.includes("recruitment")) return "Placements"
  if (title.includes("scholarship")) return "Scholarships"
  if (title.includes("library")) return "Library"
  if (title.includes("sport")) return "Sports"
  
  return null
}

// Sync circulars to Supabase
async function syncToSupabase(circulars: Circular[]): Promise<void> {
  try {
    console.log(`[AKTU Sync] Syncing ${circulars.length} circulars to Supabase...`)
    
    // Fetch existing circulars
    const { data: existing, error: fetchError } = await supabase
      .from("circulars")
      .select("title, issue_date")
    
    if (fetchError) {
      throw new Error(`Failed to fetch existing: ${fetchError.message}`)
    }
    
    console.log(`[AKTU Sync] Found ${existing?.length || 0} existing circulars`)
    
    let addedCount = 0
    let skippedCount = 0
    
    for (const circular of circulars) {
      // Check if circular already exists
      const exists = existing?.some(
        (c: any) =>
          c.title.toLowerCase() === circular.title.toLowerCase() &&
          c.issue_date === circular.issue_date
      )
      
      if (exists) {
        console.log(`[AKTU Sync] ⏭️ Skipped (duplicate): ${circular.title}`)
        skippedCount++
        continue
      }
      
      // Insert new circular
      const { error: insertError } = await supabase
        .from("circulars")
        .insert([circular])
      
      if (insertError) {
        console.warn(`[AKTU Sync] ❌ Failed to add "${circular.title}": ${insertError.message}`)
      } else {
        console.log(`[AKTU Sync] ✅ Added: ${circular.title}`)
        addedCount++
      }
    }
    
    console.log(`[AKTU Sync] ✅ Sync complete! Added: ${addedCount}, Skipped: ${skippedCount}`)
  } catch (error) {
    console.error(`[AKTU Sync] Error syncing: ${error}`)
    throw error
  }
}

serve(async (req) => {
  try {
    // Handle CORS preflight
    if (req.method === "OPTIONS") {
      return new Response(null, {
        status: 200,
        headers: {
          "Access-Control-Allow-Origin": "*",
          "Access-Control-Allow-Methods": "POST, GET, OPTIONS",
          "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
        },
      })
    }

    // JWT auth is validated by Supabase automatically before this code runs
    // We can trust that requests here are authenticated

    console.log("[AKTU Sync] Starting sync...")
    
    // Fetch circulars from AKTU
    const circulars = await fetchAktuCirculars()
    
    if (circulars.length === 0) {
      console.warn("[AKTU Sync] No circulars found")
      return new Response(
        JSON.stringify({
          success: true,
          message: "No new circulars found",
          added: 0,
          skipped: 0,
        }),
        { headers: { "Content-Type": "application/json" } }
      )
    }
    
    // Sync to Supabase
    await syncToSupabase(circulars)
    
    return new Response(
      JSON.stringify({
        success: true,
        message: "Sync completed successfully",
        totalFetched: circulars.length,
      }),
      { 
        headers: { 
          "Content-Type": "application/json",
          "Access-Control-Allow-Origin": "*",
        } 
      }
    )
  } catch (error) {
    console.error(`[AKTU Sync] Error: ${error}`)
    return new Response(
      JSON.stringify({
        success: false,
        error: error instanceof Error ? error.message : "Unknown error",
      }),
      { 
        status: 400, 
        headers: { 
          "Content-Type": "application/json",
          "Access-Control-Allow-Origin": "*",
        } 
      }
    )
  }
})
