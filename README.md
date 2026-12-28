# Accounts Payable & Vendor Aging Analysis (SQL)

## Project Goal
This project analyzes Accounts Payable (AP) invoice data to identify unmapped vendors, clean inconsistent vendor naming, categorize unpaid invoices into standard aging buckets, rank top vendors by spend and overdue balance, and track month-over-month AP spend trends.

## Tools & SQL Skills Used
- **Database:** SQLite (SQLite Online)
- **Data Quality & Cleaning:** `LEFT JOIN`, `IS NULL`, `COALESCE`, `TRIM`, `UPPER`
- **Date & Conditional Logic:** `julianday`, `strftime`, `CAST`, `CASE WHEN`
- **Multi-Step Analysis:** CTEs (`WITH`), `GROUP BY`, `ROUND`
- **Window Functions:** `RANK()`, `LAG()`

## Dataset
Two relational tables totaling **$43,810.75** across 18 invoices and 6 master vendors (August 2026 – January 2027 due dates):
- `vendors` — Master vendor directory (vendor ID, name, category, payment terms, contact email)
- `invoices` — AP invoice ledger (invoice ID, vendor name, department, amount, status, invoice date, due date)

## Key Findings
- **Unmatched Vendors:** 3 invoices totaling **$1,470.75** (`OFFICEMAX` and `STAPLES`) are missing from the vendor master list.
- **Overdue Balance:** 9 invoices totaling **$17,020.75** are currently overdue as of December 28, 2026.
- **Highest Overdue Risk:** **WeWork** has the largest overdue balance (**$8,400.00** overdue of $12,600.00 total), followed by **CloudTech** (**$5,050.00** overdue of $7,450.00 total).
- **Monthly Spend Trend:** Monthly due totals peaked in **September 2026 ($10,700.00)**, a **+$6,450.00** jump from August ($4,250.00).

## Project Files
- [`ap_aging_analysis.sql`](./ap_aging_analysis.sql) — Contains all 4 analytical SQL queries (unmatched vendor audit, AP aging buckets, top vendor ranking, and month-over-month spend trend).
