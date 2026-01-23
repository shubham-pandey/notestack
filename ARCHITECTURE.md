# 📊 Architecture Overview

## System Diagram

```
┌─────────────────────────────────────────────────────────┐
│                    Your NoteStack App                   │
│  (Flutter - iOS, Android, Web)                          │
└────────────────────┬────────────────────────────────────┘
                     │
                     │ Displays circulars
                     │ from database
                     │
┌────────────────────▼────────────────────────────────────┐
│              Supabase Database                          │
│  ┌──────────────────────────────────────────────────┐  │
│  │         circulars table                          │  │
│  │  ┌─────────────────────────────────────────────┐│  │
│  │  │ id, title, description, pdf_url, date, etc  ││  │
│  │  │ - Automatically updated daily               ││  │
│  │  │ - Duplicates prevented                      ││  │
│  │  │ - Real-time sync                            ││  │
│  │  └─────────────────────────────────────────────┘│  │
│  └──────────────────────────────────────────────────┘  │
└────────────────────┬────────────────────────────────────┘
                     │
                     │ Calls Edge Function
                     │ (every day at 2 AM)
                     │
┌────────────────────▼────────────────────────────────────┐
│         Supabase Edge Function (Deno)                   │
│  ┌──────────────────────────────────────────────────┐  │
│  │     sync-aktu-circulars/index.ts                 │  │
│  │  ┌──────────────────────────────────────────┐   │  │
│  │  │ 1. Fetch AKTU website HTML               │   │  │
│  │  │ 2. Parse circular table                  │   │  │
│  │  │ 3. Extract title, date, PDF URL          │   │  │
│  │  │ 4. Check for duplicates                  │   │  │
│  │  │ 5. Insert new records                    │   │  │
│  │  │ 6. Log results                           │   │  │
│  │  └──────────────────────────────────────────┘   │  │
│  └──────────────────────────────────────────────────┘  │
└────────────────────┬────────────────────────────────────┘
                     │
                     │ Fetches
                     │
┌────────────────────▼────────────────────────────────────┐
│          AKTU Website                                   │
│  https://erp.aktu.ac.in/.../frmCircularForWebsite      │
│  - Circular table with PDF links                       │
│  - Updated by AKTU admin                               │
└─────────────────────────────────────────────────────────┘
```

## Data Flow

### What Happens When Function Runs (Daily at 2 AM)

```
Time: 02:00 UTC
Event: Scheduled trigger fires
│
├─→ Connect to AKTU website
│   └─→ Download HTML page
│
├─→ Parse HTML
│   ├─→ Find circular table
│   ├─→ Extract rows
│   └─→ Parse each row
│
├─→ For each circular:
│   ├─→ Extract: Title, Date, PDF URL
│   ├─→ Parse: Date format (DD-MM-YYYY → YYYY-MM-DD)
│   └─→ Detect: Department from title
│
├─→ Check Supabase
│   └─→ Compare with existing records (duplicate check)
│
├─→ Add new ones to database
│   ├─→ INSERT new circular records
│   └─→ Skip duplicates
│
└─→ Return results
    ├─→ Count of added records
    ├─→ Count of skipped records
    └─→ Any errors encountered
```

## Component Breakdown

### 1️⃣ Flutter App (Your NoteStack)
**Location:** `/lib/`
- `home_screen.dart` - Main dashboard
- `supabase_circulars_screen.dart` - List of circulars
- `circulars_screen.dart` - WebView for PDFs
- `admin_sync_screen.dart` - Manual sync trigger (optional)

**Responsibility:** Display circulars from database, let user browse PDFs

### 2️⃣ Supabase Backend
**Location:** https://qtmmvsxzsljzzxuanssw.supabase.co
- Database: PostgreSQL
- Table: `circulars` (stores parsed data)
- API: REST endpoints
- Auth: Service role for Edge Function

**Responsibility:** Store and manage circular data

### 3️⃣ Edge Function (Scheduled Automation)
**Location:** `/supabase/functions/sync-aktu-circulars/index.ts`
- Language: Deno/TypeScript
- Trigger: Scheduled (cron: `0 2 * * *`)
- Runtime: Supabase serverless

**Responsibility:** Fetch, parse, sync data automatically

### 4️⃣ AKTU Website Source
**URL:** https://erp.aktu.ac.in/Webpages/Public/Circular/frmCircularForWebsite.aspx
- HTML table of circulars
- PDF links for each circular
- Updated by AKTU admin team

**Responsibility:** Source of truth for circulars

## Files You Need to Know

### Core Implementation
```
supabase/functions/sync-aktu-circulars/index.ts
└─ Main Edge Function code
   ├─ Fetches from AKTU
   ├─ Parses HTML
   ├─ Syncs to database
   └─ Logs results
```

### Configuration
```
supabase/config.toml
└─ Project configuration

.supabase/
└─ Project secrets (not committed)
```

### Documentation
```
START_HERE.md
├─ 30-second quick start
QUICK_DEPLOY.md
├─ 5-minute checklist
OPTION3_SETUP_GUIDE.md
├─ Complete walkthrough
SETUP_SUMMARY.md
├─ Full reference guide
GET_SERVICE_ROLE_KEY.md
├─ Key retrieval instructions
```

## Environment & Secrets

### Public (OK to share)
```
SUPABASE_URL = "https://qtmmvsxzsljzzxuanssw.supabase.co"
SUPABASE_ANON_KEY = "sb_publishable_..." (public key)
```

### Secret (NEVER share)
```
SUPABASE_SERVICE_ROLE_KEY = "sbp_..." (secret key)
- Stored in: Supabase secrets manager
- Used by: Edge Function only
- Access: All admin capabilities
```

## Deployment Architecture

### Local Development
```
Your Mac → Supabase CLI → Cloud Project
                          ├─ Test function
                          ├─ Deploy updates
                          └─ View logs
```

### Production
```
Cron Scheduler (Supabase) → Edge Function → Database
     ↓ (daily 2 AM)
   AKTU Website
```

## Security Model

```
┌─────────────────────────────┐
│ Your Flutter App            │
│ (Public - safe to share)    │
│ Uses: Anon Public Key       │
└─────────────────────────────┘
           ↓
┌─────────────────────────────┐
│ Supabase REST API           │
│ (Read-only for app)         │
│ Policies: Row Level Security│
└─────────────────────────────┘
           ↓
┌─────────────────────────────┐
│ Database (Circulars Table)  │
│ (Data only)                 │
└─────────────────────────────┘
           ↑
┌─────────────────────────────┐
│ Edge Function               │
│ (Admin - secret key)        │
│ Can: Create/Update/Delete   │
└─────────────────────────────┘
           ↑
┌─────────────────────────────┐
│ Supabase Cron Scheduler     │
│ (Triggers daily)            │
└─────────────────────────────┘
```

## Scale & Performance

### Typical Usage
- **Sync time:** < 30 seconds
- **Database queries:** 50-100
- **Network calls:** 1 (to AKTU)
- **Storage:** ~100 KB per day of new circulars
- **Cost:** Free tier is sufficient

### With Lots of Users
- **App reads:** Unlimited (cached)
- **Sync runs:** Fixed daily (cheap)
- **Bandwidth:** Minimal (< 1MB/day)
- **Cost:** Stays within free tier

## Monitoring & Debugging

### Real-Time Logs
```bash
supabase functions logs sync-aktu-circulars --limit 50
```

### Manual Invocation
```bash
supabase functions invoke sync-aktu-circulars --no-verify-jwt
```

### Dashboard
```
https://qtmmvsxzsljzzxuanssw.supabase.co
→ Functions
→ sync-aktu-circulars
→ Logs tab (see execution history)
```

## Next Steps

1. **Deploy:** Use `START_HERE.md` - 4 simple commands
2. **Verify:** Check logs after first sync
3. **Monitor:** Weekly check of dashboard
4. **Optimize:** Adjust schedule if needed
5. **Extend:** Add push notifications (optional)

---

**Everything is connected and ready to go!** 🎉
