USE workforce_intelligence;

DROP TABLE IF EXISTS workforce_overview;
CREATE TABLE workforce_overview AS
(SELECT COUNT(*) AS total_employees,
SUM(CASE WHEN Attrition = 'No' THEN 1 ELSE 0 END) AS active_employees,
SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
ROUND((1 - AVG(AttritionFlag)) * 100, 2) AS retention_rate,
ROUND(AVG(Age), 2) AS average_age,
ROUND(AVG(MonthlyIncome), 2) AS average_monthly_salary,
SUM(MonthlyIncome) AS total_monthly_payroll,
ROUND(AVG(TotalWorkingYears), 2) AS average_experience,
ROUND(AVG(YearsAtCompany), 2) AS average_tenure,
ROUND(AVG(PerformanceRating), 2) AS average_performance,
ROUND(AVG(JobSatisfaction), 2) AS average_job_satisfaction
FROM joined_cleaned);

select * from workforce_overview;

DROP TABLE IF EXISTS department_summary;
CREATE TABLE department_summary AS
SELECT Department,
COUNT(*) AS total_employees,
SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS employees_left,
SUM(CASE WHEN Attrition = 'No' THEN 1 ELSE 0 END) AS employees_retained,
ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
ROUND(AVG(MonthlyIncome), 2) AS average_salary,
SUM(MonthlyIncome) AS total_monthly_payroll,
ROUND(AVG(Age), 2) AS average_age,
ROUND(AVG(YearsAtCompany), 2) AS average_tenure,
ROUND(AVG(JobSatisfaction), 2) AS average_job_satisfaction,
ROUND(AVG(PerformanceRating), 2) AS average_performance
FROM joined_cleaned
GROUP BY Department
ORDER BY attrition_rate DESC;

select * from department_summary;

DROP TABLE IF EXISTS JobRole_summary;
CREATE TABLE JobRole_summary AS
SELECT JobRole,
COUNT(*) AS total_employees,
SUM(AttritionFlag) AS employees_left,
COUNT(*) - SUM(AttritionFlag) AS employees_retained,
ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
ROUND(AVG(MonthlyIncome), 2) AS average_salary,
SUM(MonthlyIncome) AS total_payroll,
ROUND(AVG(JobLevel), 2) AS average_job_level,
ROUND(AVG(JobSatisfaction), 2) AS average_satisfaction,
ROUND(AVG(PerformanceRating), 2) AS average_performance, ROUND(AVG(YearsInCurrentRole), 2) AS average_years_current_role,
ROUND(AVG(YearsSinceLastPromotion), 2) AS average_years_since_promotion
FROM joined_cleaned
GROUP BY JobRole
ORDER BY attrition_rate DESC;

select * from JobRole_summary;

DROP TABLE IF EXISTS Demographics;
CREATE TABLE Demographics AS
SELECT AgeGroup, Gender, MaritalStatus, EducationLevel,
COUNT(*) AS total_employees,
SUM(AttritionFlag) AS employees_left,
COUNT(*) - SUM(AttritionFlag) AS employees_retained,
ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
ROUND(AVG(MonthlyIncome), 2) AS average_salary,
ROUND(AVG(YearsAtCompany), 2) AS average_tenure,
ROUND(AVG(JobSatisfaction), 2) AS average_satisfaction
FROM joined_cleaned
GROUP BY AgeGroup, Gender, MaritalStatus, EducationLevel
ORDER BY attrition_rate DESC;

select * from Demographics;

DROP TABLE IF EXISTS job_satisfaction;
CREATE TABLE job_satisfaction AS
SELECT
    'Job Satisfaction' AS satisfaction_type,
    JobSatisfactionLabel AS satisfaction_level,
    COUNT(*) AS total_employees,
    SUM(AttritionFlag) AS employees_left,
    COUNT(*) - SUM(AttritionFlag) AS employees_retained,
    ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary,
    ROUND(AVG(YearsAtCompany), 2) AS average_tenure
FROM joined_cleaned
GROUP BY JobSatisfactionLabel
UNION ALL
SELECT
    'Environment Satisfaction',
    EnvironmentSatisfactionLabel,
    COUNT(*),
    SUM(AttritionFlag),
    COUNT(*) - SUM(AttritionFlag),
    ROUND(AVG(AttritionFlag) * 100, 2),
    ROUND(AVG(MonthlyIncome), 2),
    ROUND(AVG(YearsAtCompany), 2)
FROM joined_cleaned
GROUP BY EnvironmentSatisfactionLabel
UNION ALL
SELECT
    'Relationship Satisfaction',
    RelationshipSatisfactionLabel,
    COUNT(*),
    SUM(AttritionFlag),
    COUNT(*) - SUM(AttritionFlag),
    ROUND(AVG(AttritionFlag) * 100, 2),
    ROUND(AVG(MonthlyIncome), 2),
    ROUND(AVG(YearsAtCompany), 2)
FROM joined_cleaned
GROUP BY RelationshipSatisfactionLabel
UNION ALL
SELECT
    'Work Life Balance',
    WorkLifeBalanceLabel,
    COUNT(*),
    SUM(AttritionFlag),
    COUNT(*) - SUM(AttritionFlag),
    ROUND(AVG(AttritionFlag) * 100, 2),
    ROUND(AVG(MonthlyIncome), 2),
    ROUND(AVG(YearsAtCompany), 2)
FROM joined_cleaned
GROUP BY WorkLifeBalanceLabel;

SELECT * FROM job_satisfaction;

DROP TABLE IF EXISTS Overtime;
CREATE TABLE Overtime AS
SELECT
    OverTime,
    COUNT(*) AS total_employees,
    SUM(OverTimeFlag) AS overtime_employees,
    SUM(AttritionFlag) AS employees_left,
    COUNT(*) - SUM(AttritionFlag) AS employees_retained,
    ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary,
    ROUND(AVG(TotalWorkingYears), 2) AS average_experience,
    ROUND(AVG(JobSatisfaction), 2) AS average_satisfaction,
    ROUND(AVG(WorkLifeBalance), 2) AS average_work_life_balance
FROM joined_cleaned
GROUP BY OverTime
ORDER BY attrition_rate DESC;
select * from Overtime;

DROP TABLE IF EXISTS Compensation_department;
CREATE TABLE Compensation_department AS
SELECT
    Department,
    COUNT(*) AS total_employees,
    SUM(MonthlyIncome) AS total_monthly_payroll,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary,
    MIN(MonthlyIncome) AS minimum_salary,
    MAX(MonthlyIncome) AS maximum_salary,
    ROUND(STDDEV_POP(MonthlyIncome), 2) AS salary_standard_deviation,
    ROUND(AVG(PercentSalaryHike), 2) AS average_salary_hike,
    ROUND(AVG(JobLevel), 2) AS average_job_level,
    ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate
FROM joined_cleaned
GROUP BY Department
ORDER BY average_salary DESC;
select * from Compensation_department;

DROP TABLE IF EXISTS Income_Range;
CREATE TABLE Income_Range AS
SELECT IncomeBand,
    COUNT(*) AS total_employees,
    SUM(AttritionFlag) AS employees_left,
    COUNT(*) - SUM(AttritionFlag) AS employees_retained,
    ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary,
    SUM(MonthlyIncome) AS total_monthly_payroll,
    ROUND(AVG(JobSatisfaction), 2) AS average_job_satisfaction,
    ROUND(AVG(PerformanceRating), 2) AS average_performance,
    ROUND(AVG(YearsAtCompany), 2) AS average_tenure
FROM joined_cleaned
GROUP BY IncomeBand
ORDER BY average_salary;
select * from Income_Range;

DROP TABLE IF EXISTS Performance_Analysis;
CREATE TABLE Performance_Analysis AS
SELECT PerformanceRating, PerformanceLabel,
    COUNT(*) AS total_employees,
    SUM(AttritionFlag) AS employees_left,
    COUNT(*) - SUM(AttritionFlag) AS employees_retained,
    ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary,
    ROUND(AVG(PercentSalaryHike), 2) AS average_salary_hike,
    ROUND(AVG(JobSatisfaction), 2) AS average_satisfaction,
    ROUND(AVG(JobInvolvement), 2) AS average_job_involvement,
    ROUND(AVG(YearsAtCompany), 2) AS average_tenure
FROM joined_cleaned
GROUP BY PerformanceRating, PerformanceLabel
ORDER BY PerformanceRating;
select * from Performance_Analysis;

DROP TABLE IF EXISTS Employee_Experience;
CREATE TABLE Employee_Experience AS
SELECT
    JobInvolvementLabel,
    JobSatisfactionLabel,
    EnvironmentSatisfactionLabel,
    WorkLifeBalanceLabel,
    COUNT(*) AS total_employees,
    ROUND(AVG(JobInvolvement), 2) AS average_job_involvement,
    ROUND(AVG(JobSatisfaction), 2) AS average_job_satisfaction,
    ROUND(AVG(EnvironmentSatisfaction), 2) AS average_environment_satisfaction,
    ROUND(AVG(RelationshipSatisfaction), 2) AS average_relationship_satisfaction,
    ROUND(AVG(WorkLifeBalance), 2) AS average_work_life_balance,
    SUM(AttritionFlag) AS employees_left,
    ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate
FROM joined_cleaned
GROUP BY JobInvolvementLabel, JobSatisfactionLabel, EnvironmentSatisfactionLabel, WorkLifeBalanceLabel
ORDER BY attrition_rate DESC;
select * from Employee_Experience;

DROP TABLE IF EXISTS Training_Development ;
CREATE TABLE Training_Development AS
SELECT TrainingTimesLastYear,
    COUNT(*) AS total_employees,
    SUM(AttritionFlag) AS employees_left,
    COUNT(*) - SUM(AttritionFlag) AS employees_retained,
    ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
    ROUND(AVG(PerformanceRating), 2) AS average_performance,
    ROUND(AVG(JobSatisfaction), 2) AS average_job_satisfaction,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary,
    ROUND(AVG(YearsAtCompany), 2) AS average_tenure
FROM joined_cleaned
GROUP BY TrainingTimesLastYear
ORDER BY TrainingTimesLastYear;
select * from Training_Development;

DROP TABLE IF EXISTS Workforce_analysis;
CREATE TABLE Workforce_analysis AS
SELECT risk_segment,
    COUNT(*) AS total_employees,
    SUM(AttritionFlag) AS employees_left,
    COUNT(*) - SUM(AttritionFlag) AS employees_retained,
    ROUND(AVG(AttritionFlag) * 100, 2) AS attrition_rate,
    ROUND(AVG(MonthlyIncome), 2) AS average_salary,
    ROUND(AVG(JobSatisfaction), 2) AS average_job_satisfaction,
    ROUND(AVG(EnvironmentSatisfaction), 2) AS average_environment_satisfaction,
    ROUND(AVG(WorkLifeBalance), 2) AS average_work_life_balance,
    ROUND(AVG(YearsAtCompany), 2) AS average_tenure,
    ROUND(AVG(YearsSinceLastPromotion), 2) AS average_years_since_promotion
FROM (
    SELECT
        EmployeeNumber,
        AttritionFlag,
        MonthlyIncome,
        JobSatisfaction,
        EnvironmentSatisfaction,
        WorkLifeBalance,
        YearsAtCompany,
        YearsSinceLastPromotion,
        CASE
            WHEN OverTime = 'Yes' AND JobSatisfaction <= 2 AND WorkLifeBalance <= 2
                THEN 'Multiple Risk Indicators'
            WHEN OverTime = 'Yes' OR JobSatisfaction <= 2 OR EnvironmentSatisfaction <= 2 OR WorkLifeBalance <= 2 OR YearsSinceLastPromotion >= 5
                THEN 'One or More Risk Indicators'
            ELSE 'Fewer Selected Risk Indicators'
        END AS risk_segment
    FROM joined_cleaned
) AS employee_risk
GROUP BY risk_segment
ORDER BY attrition_rate DESC;
select * from Workforce_analysis;

SELECT
    TABLE_NAME
FROM information_schema.tables
WHERE TABLE_SCHEMA = 'workforce_intelligence'
ORDER BY TABLE_NAME;

USE workforce_intelligence;

SHOW TABLES;