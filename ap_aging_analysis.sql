-- Query 1: Flag invoices with vendors missing from the vendor master list
SELECT i.invoice_id,
       UPPER(TRIM(i.vendor_name)) AS clean_vendor,
       i.department,
       i.amount,
       i.status,
       i.due_date,
       COALESCE(v.payment_terms, 'Missing Vendor / Terms') AS payment_terms_check
FROM invoices AS i
LEFT JOIN vendors AS v
  ON UPPER(TRIM(i.vendor_name)) = UPPER(TRIM(v.vendor_name))
WHERE v.vendor_id IS NULL
ORDER BY i.amount DESC;


-- Query 2: AP Aging Buckets for all unpaid invoices (as of 2026-12-28)
WITH aging_base AS (
  SELECT invoice_id,
         UPPER(TRIM(vendor_name)) AS clean_vendor,
         department,
         amount,
         status,
         due_date,
         CAST(julianday('2026-12-28') - julianday(due_date) AS INTEGER) AS days_past_due
  FROM invoices
  WHERE status != 'Paid'
)
SELECT CASE
         WHEN days_past_due <= 0 THEN 'Current (Not Due)'
         WHEN days_past_due BETWEEN 1 AND 30 THEN '1-30 Days'
         WHEN days_past_due BETWEEN 31 AND 60 THEN '31-60 Days'
         ELSE '60+ Days'
       END AS aging_bucket,
       COUNT(*) AS invoice_count,
       ROUND(SUM(amount), 2) AS total_amount
FROM aging_base
GROUP BY aging_bucket
ORDER BY total_amount DESC;


-- Query 3: Top Vendors by Total Spend and Overdue Balance
WITH vendor_summary AS (
  SELECT UPPER(TRIM(vendor_name)) AS clean_vendor,
         COUNT(*) AS invoice_count,
         ROUND(SUM(amount), 2) AS total_spend,
         ROUND(SUM(CASE WHEN status = 'Overdue' THEN amount ELSE 0 END), 2) AS overdue_amount
  FROM invoices
  GROUP BY UPPER(TRIM(vendor_name))
)
SELECT RANK() OVER (ORDER BY total_spend DESC) AS spend_rank,
       clean_vendor,
       invoice_count,
       total_spend,
       overdue_amount
FROM vendor_summary
ORDER BY spend_rank;


-- Query 4: Month-over-Month AP Spend Trend
WITH monthly_spend AS (
  SELECT strftime('%Y-%m', due_date) AS due_month,
         COUNT(*) AS invoice_count,
         ROUND(SUM(amount), 2) AS total_amount
  FROM invoices
  GROUP BY strftime('%Y-%m', due_date)
)
SELECT due_month,
       invoice_count,
       total_amount,
       LAG(total_amount) OVER (ORDER BY due_month) AS prior_month,
       ROUND(total_amount - LAG(total_amount) OVER (ORDER BY due_month), 2) AS mom_change
FROM monthly_spend
ORDER BY due_month;


