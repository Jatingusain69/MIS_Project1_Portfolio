-- Project 1: TP-to-IP Migration MIS Reporting
-- MySQL 8+ | FIXED version of the starter script
-- Change vs starter: CURDATE() replaced by @report_date, so results do not change every day.

CREATE DATABASE IF NOT EXISTS mis_migration;
USE mis_migration;

-- Fixed reporting date. Session variable: re-run this line whenever you open a new Workbench tab.
SET @report_date = '2026-12-01';

-- Re-runnable: drop the child table first, then the parent
DROP TABLE IF EXISTS migration_tracker;
DROP TABLE IF EXISTS partner_master;

-- 1. Partner master
CREATE TABLE partner_master (
    Partner_ID       VARCHAR(10) PRIMARY KEY,
    Partner_Name     VARCHAR(100),
    Circle           VARCHAR(50),
    Partner_Manager  VARCHAR(100)
);

-- 2. Migration tracker
CREATE TABLE migration_tracker (
    Circuit_ID                VARCHAR(20) PRIMARY KEY,
    Customer_ID               VARCHAR(20),
    Partner_ID                VARCHAR(10),
    Circle                    VARCHAR(50),
    Circuit_Type              VARCHAR(50),
    Migration_Start_Date      DATE,
    Target_Completion_Date    DATE,
    Actual_Completion_Date    DATE NULL,
    Status                    VARCHAR(30),
    Priority                  VARCHAR(20),
    Billable_Deliverable      VARCHAR(10),
    Timesheet_Hours           DECIMAL(6,2),
    Milestone_Signoff         VARCHAR(30),
    CONSTRAINT fk_partner FOREIGN KEY (Partner_ID) REFERENCES partner_master(Partner_ID)
);

-- IMPORT (Workbench > Table Data Import Wizard):
--   1) partner_master.csv      -> partner_master
--   2) migration_tracker.csv   -> migration_tracker
-- If blank dates cause an error, use the LOAD DATA version at the bottom of this file.

-- ---------------------------------------------------------------
-- CHECK 1: row count (expect 60)
-- ---------------------------------------------------------------
SELECT COUNT(*) AS total_circuits
FROM migration_tracker;

-- ---------------------------------------------------------------
-- QUERY 2: status summary
-- expect Completed 27 (45.00%), Pending 16, In Progress 15, On Hold 2
-- ---------------------------------------------------------------
SELECT Status,
       COUNT(*) AS circuit_count,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM migration_tracker), 2) AS pct_of_total
FROM migration_tracker
GROUP BY Status
ORDER BY circuit_count DESC;

-- ---------------------------------------------------------------
-- QUERY 3: partner-wise performance
-- expect PT002 60.00%, PT001 53.33%, PT003 53.33%, PT004 13.33%
-- ---------------------------------------------------------------
SELECT p.Partner_ID,
       p.Partner_Name,
       COUNT(m.Circuit_ID) AS total_circuits,
       SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END) AS completed_circuits,
       ROUND(100.0 * SUM(CASE WHEN m.Status = 'Completed' THEN 1 ELSE 0 END)
             / NULLIF(COUNT(m.Circuit_ID), 0), 2) AS completion_pct
FROM migration_tracker m
JOIN partner_master p ON m.Partner_ID = p.Partner_ID
GROUP BY p.Partner_ID, p.Partner_Name
ORDER BY completion_pct DESC;

-- ---------------------------------------------------------------
-- QUERY 4: overdue open circuits as of @report_date
-- expect 30 rows; top row CIR0039, 26 days overdue
-- ---------------------------------------------------------------
SELECT Circuit_ID,
       Partner_ID,
       Circle,
       Priority,
       Status,
       Target_Completion_Date,
       DATEDIFF(@report_date, Target_Completion_Date) AS days_overdue
FROM migration_tracker
WHERE Status <> 'Completed'
  AND Target_Completion_Date < @report_date
ORDER BY days_overdue DESC;

-- ---------------------------------------------------------------
-- QUERY 5: SLA status per circuit
-- Met = completed on/before target | Breached = late completion or open past target | Open = not yet due
-- ---------------------------------------------------------------
SELECT Circuit_ID,
       Partner_ID,
       Status,
       Target_Completion_Date,
       Actual_Completion_Date,
       CASE
         WHEN Status = 'Completed' AND Actual_Completion_Date <= Target_Completion_Date THEN 'Met'
         WHEN Status = 'Completed'                                                      THEN 'Breached'
         WHEN Target_Completion_Date < @report_date                                     THEN 'Breached'
         ELSE 'Open'
       END AS SLA_Status
FROM migration_tracker;

-- ---------------------------------------------------------------
-- QUERY 6: SLA summary (expect Met 23, Breached 34, Open 3)
-- ---------------------------------------------------------------
SELECT SLA_Status, COUNT(*) AS circuits
FROM (
    SELECT CASE
             WHEN Status = 'Completed' AND Actual_Completion_Date <= Target_Completion_Date THEN 'Met'
             WHEN Status = 'Completed'                                                      THEN 'Breached'
             WHEN Target_Completion_Date < @report_date                                     THEN 'Breached'
             ELSE 'Open'
           END AS SLA_Status
    FROM migration_tracker
) s
GROUP BY SLA_Status
ORDER BY circuits DESC;

-- ---------------------------------------------------------------
-- QUERY 7: timesheet hours by partner (total 299)
-- expect PT001 86, PT003 85, PT002 64, PT004 64
-- ---------------------------------------------------------------
SELECT p.Partner_Name,
       SUM(m.Timesheet_Hours) AS total_timesheet_hours
FROM migration_tracker m
JOIN partner_master p ON m.Partner_ID = p.Partner_ID
GROUP BY p.Partner_Name
ORDER BY total_timesheet_hours DESC;

-- ---------------------------------------------------------------
-- QUERY 8: pending milestone sign-offs (expect 25 rows)
-- ---------------------------------------------------------------
SELECT Circuit_ID, Partner_ID, Status, Milestone_Signoff
FROM migration_tracker
WHERE Milestone_Signoff = 'Pending'
ORDER BY Partner_ID, Circuit_ID;

-- ---------------------------------------------------------------
-- QUERY 9: completed circuits still waiting for sign-off (expect 10 rows)
-- ---------------------------------------------------------------
SELECT Circuit_ID, Partner_ID, Actual_Completion_Date
FROM migration_tracker
WHERE Status = 'Completed'
  AND Milestone_Signoff = 'Pending'
ORDER BY Partner_ID, Circuit_ID;

-- ---------------------------------------------------------------
-- DATA QUALITY 10: duplicate circuit IDs (expect 0 rows)
-- ---------------------------------------------------------------
SELECT Circuit_ID, COUNT(*) AS duplicate_count
FROM migration_tracker
GROUP BY Circuit_ID
HAVING COUNT(*) > 1;

-- ---------------------------------------------------------------
-- DATA QUALITY 11: status vs date consistency (both expect 0)
-- ---------------------------------------------------------------
SELECT COUNT(*) AS completed_without_actual_date
FROM migration_tracker
WHERE Status = 'Completed' AND Actual_Completion_Date IS NULL;

SELECT COUNT(*) AS open_with_actual_date
FROM migration_tracker
WHERE Status <> 'Completed' AND Actual_Completion_Date IS NOT NULL;

-- ---------------------------------------------------------------
-- OPTIONAL: LOAD DATA version (use only if the Wizard fails on blank dates)
-- Needs local_infile enabled. Change the path. If rows fail, try LINES TERMINATED BY '\r\n'
-- ---------------------------------------------------------------
-- LOAD DATA LOCAL INFILE 'C:/path/to/migration_tracker.csv'
-- INTO TABLE migration_tracker
-- FIELDS TERMINATED BY ','
-- LINES TERMINATED BY '\n'
-- IGNORE 1 LINES
-- (Circuit_ID, Customer_ID, Partner_ID, Circle, Circuit_Type, Migration_Start_Date,
--  Target_Completion_Date, @actual_date, Status, Priority, Billable_Deliverable,
--  Timesheet_Hours, Milestone_Signoff)
-- SET Actual_Completion_Date = NULLIF(@actual_date, '');
