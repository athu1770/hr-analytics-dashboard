/* ============================================================
   HR ANALYTICS - SQL QUERIES
   Works with MySQL / PostgreSQL / SQLite (minor syntax tweaks
   may be needed for date functions depending on engine).

   STEP 1: Create the table
   STEP 2: Import HR_Employee_Data.csv into this table
           - MySQL Workbench: Table Data Import Wizard
           - pgAdmin: Import/Export Data
           - SQLite: .mode csv  /  .import HR_Employee_Data.csv employees
   STEP 3: Run the analysis queries below
   ============================================================ */
drop table employees;

CREATE TABLE employees (
    EmployeeID              INT PRIMARY KEY,
    Age                     INT,
    Gender                  VARCHAR(10),
    MaritalStatus           VARCHAR(15),
    City                    VARCHAR(30),
    Department              VARCHAR(40),
    JobRole                 VARCHAR(40),
    EducationField          VARCHAR(30),
    Education               INT,
    HireDate                DATE,
    YearsAtCompany          INT,
    YearsInCurrentRole      INT,
    TotalWorkingYears       INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager    INT,
    MonthlyIncome           INT,
    PercentSalaryHike       INT,
    StockOptionLevel        INT,
    OverTime                VARCHAR(5),
    BusinessTravel          VARCHAR(25),
    DistanceFromHome        INT,
    TrainingTimesLastYear   INT,
    PerformanceRating       INT,
    JobSatisfaction         INT,
    EnvironmentSatisfaction INT,
    WorkLifeBalance         INT,
    Attrition               VARCHAR(5)
);

/* ------------------------------------------------------------
   1. Overall headcount and attrition rate
   ------------------------------------------------------------ */
SELECT
    COUNT(*)                                                AS total_employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)      AS total_exits,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_rate_pct
FROM employees;

/* ------------------------------------------------------------
   2. Attrition rate by department
   ------------------------------------------------------------ */
SELECT
    Department,
    COUNT(*)                                                AS headcount,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END)      AS exits,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_rate_pct
FROM employees
GROUP BY Department
ORDER BY attrition_rate_pct DESC;

/* ------------------------------------------------------------
   3. Average monthly income by department and job role
   ------------------------------------------------------------ */
SELECT
    Department,
    JobRole,
    COUNT(*)            AS headcount,
    ROUND(AVG(MonthlyIncome), 0) AS avg_monthly_income
FROM employees
GROUP BY Department, JobRole
ORDER BY Department, avg_monthly_income DESC;

/* ------------------------------------------------------------
   4. Attrition rate by overtime status
   ------------------------------------------------------------ */
SELECT
    OverTime,
    COUNT(*) AS headcount,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_rate_pct
FROM employees
GROUP BY OverTime;

/* ------------------------------------------------------------
   5. Attrition rate by age band
   ------------------------------------------------------------ */
SELECT
    CASE
        WHEN Age < 25 THEN '<25'
        WHEN Age < 35 THEN '25-34'
        WHEN Age < 45 THEN '35-44'
        WHEN Age < 55 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    COUNT(*) AS headcount,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_rate_pct
FROM employees
GROUP BY age_group
ORDER BY age_group;

/* ------------------------------------------------------------
   6. Top 5 highest-paid employees per department (window function)
   ------------------------------------------------------------ */
SELECT *
FROM (
    SELECT
        EmployeeID, Department, JobRole, MonthlyIncome,
        RANK() OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC) AS income_rank
    FROM employees
) ranked
WHERE income_rank <= 5;

/* ------------------------------------------------------------
   7. Tenure buckets vs attrition
   ------------------------------------------------------------ */
SELECT
    CASE
        WHEN YearsAtCompany < 2 THEN '0-1 yrs'
        WHEN YearsAtCompany < 6 THEN '2-5 yrs'
        WHEN YearsAtCompany < 11 THEN '6-10 yrs'
        ELSE '10+ yrs'
    END AS tenure_group,
    COUNT(*) AS headcount,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_rate_pct
FROM employees
GROUP BY tenure_group
ORDER BY tenure_group;

/* ------------------------------------------------------------
   8. Job satisfaction vs attrition
   ------------------------------------------------------------ */
SELECT
    JobSatisfaction,
    COUNT(*) AS headcount,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 2) AS attrition_rate_pct
FROM employees
GROUP BY JobSatisfaction
ORDER BY JobSatisfaction;

/* ------------------------------------------------------------
   9. Gender pay gap check by job role
   ------------------------------------------------------------ */
SELECT
    JobRole,
    ROUND(AVG(CASE WHEN Gender = 'Male' THEN MonthlyIncome END), 0)   AS avg_income_male,
    ROUND(AVG(CASE WHEN Gender = 'Female' THEN MonthlyIncome END), 0) AS avg_income_female
FROM employees
GROUP BY JobRole
ORDER BY JobRole;

/* ------------------------------------------------------------
   10. Employees due for promotion review (3+ years since last promotion)
   ------------------------------------------------------------ */
SELECT EmployeeID, Department, JobRole, YearsSinceLastPromotion, PerformanceRating
FROM employees
WHERE YearsSinceLastPromotion >= 3 AND PerformanceRating >= 3
ORDER BY YearsSinceLastPromotion DESC;
