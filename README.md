## Project 1: TP-to-IP Migration MIS Reporting

An end-to-end MIS for tracking 60 network circuits across 4 delivery partners. It covers SLA monitoring, overdue reporting and partner performance, built in Excel, MySQL and Power BI.

*Self-directed project using fictional data.*

## Objective
Give management one view of migration progress, SLA performance, overdue work and sign-off gaps, built from raw tracker data.

## Approach
- **Excel:** Data quality checks, an SLA_Status formula driven by a fixed report date, and a partner summary using COUNTIFS.
- **SQL:** Two related tables with a foreign key, CSV import, and 13 analysis and data quality queries.
- **Power BI:** DAX measures for KPIs, overdue and SLA, and a dashboard with partner-level visuals.

## Key Findings (as of 01-Dec-2026)
- **Progress:** 27 of 60 circuits completed (45%). 30 open circuits are past target.
- **SLA:** 23 met, 34 breached, 3 open.
- **Partner risk:** BluePeak Systems (PT004) has the lowest completion rate (13%) and the most overdue circuits (11 of 15).
- **Governance:** 10 completed circuits still have pending milestone sign-off.

## Skills Demonstrated
Excel (tables, named ranges, COUNTIFS, SLA logic) · SQL (joins, CASE, aggregation, data quality checks) · Power BI (data model, DAX measures, dashboard design) · MIS reporting and business rule definition

## How to Reproduce
1. **Excel:** Open `excel/MIS_Project1_Analysis.xlsx` and check the DQ_Checks sheet shows PASS.
2. **SQL:** Run `sql/migration_analysis.sql` in MySQL 8, import the two CSVs from `data/`, and run the queries.
3. **Power BI:** Load the same data and add the measures from `powerbi/dax_measures.dax`.

## Repository Contents
| Folder | Contents |
|---|---|
| `data/` | Source CSV files |
| `excel/` | Analysis workbook |
| `sql/` | Database script and queries |
| `powerbi/` | DAX measures and dashboard |
| `docs/` | Build guide |
| `screenshots/` | Dashboard and query outputs |

## Assumptions and Limitations
- All data is fictional.
- The report date is fixed at 01-Dec-2026. Update it in Settings (Excel), `@report_date` (SQL) and `Report Date` (DAX) when you refresh the data.
- Each partner maps to one circle, so circle and partner views show the same split.
