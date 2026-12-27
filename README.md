# Clinic Patient Visits Analysis

An analysis of 200 clinic visit records using MySQL and Power BI.

![Dashboard](dashboard.png)

## Questions

1. How are visits distributed across age groups?
2. What are the most common diagnoses?
3. How many visits does an average patient make, and who visits most often?
4. Which procedures (CPT codes) are performed most often?

## Key findings

- **Visits are concentrated in a group of regular patients.** 20 of 42 patients account for 89% of visits, while the other 22 came only once. *Recommendation:* make short follow-up calls to find out why they did not return.
- **Hypertension is the most common diagnosis.** It appears in 9.5% of all visits and about a third of visits by patients aged 65+ (10 of 29). *Recommendation:* send regular check-up reminders, starting with patients aged 65+.
- **Patients aged 40–64 account for 51% of visits.** A third of those visits (34 of 102) involve asthma, hyperlipidemia, hypertension or type 2 diabetes. *Recommendation:* pilot a partnership with a dietitian.

## Approach

1. Imported the raw CSV into MySQL and kept the raw table unchanged.
2. Converted text dates to `DATE` in a separate table.
3. Calculated each patient's age on the visit date and assigned age groups in a view.
4. Answered the questions with SQL, then built the dashboard in Power BI and checked its numbers against the SQL results.

## Data limitations

- Each row is counted as one visit, because the same `visit_id` appears with different dates and patient details.
- Every patient ID with more than one row has conflicting birth dates and sexes, so patient-level figures are approximate.
- Some CPT codes, such as `12345` and `23456`, appear to be placeholder values.

## Files

| File | Description |
|---|---|
| `clinic_queries.sql` | Data preparation and analysis queries |
| `clinic_dashboard.pbix` | Power BI report (connects to a local database, so refreshing will not work on other computers) |
| `clinic_dashboard.pdf` | PDF version of the report |
| `dashboard.png` | Dashboard screenshot |
