# Nepal IT Colleges — Normalized SQLite Database 

This repository contains a **fully normalized SQLite database** of IT colleges in Nepal, along with a reusable SQL query pack and end-user documentation.  
The goal is to enable the company to quickly explore insights such as **province-wise distribution, affiliated universities, ownership patterns, fee ranges, and programs offered**—without needing Python or Excel.

---

## Repository Contents

``
| File | Purpose |
|------|---------|
| `nepal_it_colleges.db` | Main SQLite database (open this file to query data) |
| `schema.sql` | Database schema (tables, constraints, indexes, view definitions) |
| `queries.sql` | Ready-to-run SQL queries for common insights |
| `SQLiteDatabaseUserGuide.pdf` | Step-by-step user guide with screenshots |
| `README_SQLite.txt` | Quick-start instructions (short version) |
| `nepal_it_colleges.sqbpro` | Optional DB Browser project file (convenience) |

---
``

## Quick Start (No Coding Required)

### Option A — DB Browser for SQLite (Recommended)
1. Install **DB Browser for SQLite**: https://sqlitebrowser.org/dl/  
2. Open DB Browser → click **Open Database**
3. Select: `nepal_it_colleges.db`
4. Go to the **Execute SQL** tab
5. Open `queries.sql` (or copy/paste a query) and click **Run**

 This is the easiest way for non-technical users to run queries and export results.

---

## How the Data is Structured (Normalized)

The database is designed in a normalized form to reduce duplication and ensure consistency.  
For day-to-day querying, you should use the **analyst-friendly view**:

###  Recommended View
```sql
SELECT * FROM v_offerings LIMIT 20;
