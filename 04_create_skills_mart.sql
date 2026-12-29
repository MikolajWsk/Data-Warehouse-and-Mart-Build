CREATE SCHEMA IF NOT EXISTS skills_mart;

DROP TABLE IF EXISTS skills_mart.skill_demand_monthly_dim;
DROP TABLE IF EXISTS skills_mart.skills_dim;
DROP TABLE IF EXISTS skills_mart.date_month_dim;

SELECT '=== Loading Skills Dimension ===' AS info;

CREATE TABLE skills_mart.skills_dim (
    skill_id INT PRIMARY KEY,
    name VARCHAR,
    type VARCHAR
);


INSERT INTO skills_mart.skills_dim (skill_id, name, type)
SELECT
    skill_id,
    name,
    type
FROM main.skills_dim;

SELECT '=== Loading Date Month Dimension ===' AS info;

CREATE TABLE skills_mart.date_month_dim (
    month_start_date DATE PRIMARY KEY,
    year INT,
    month INT,
    quarter INT,
    quarter_name VARCHAR,
    year_quarter_name VARCHAR
);

INSERT INTO skills_mart.date_month_dim (month_start_date, year, month, quarter, quarter_name, year_quarter_name)
SELECT DISTINCT
    DATE_TRUNC('month', job_posted_date) AS month_start_date,
    EXTRACT(YEAR FROM job_posted_date) AS year,
    EXTRACT(MONTH FROM job_posted_date) AS month,
    EXTRACT(QUARTER FROM job_posted_date) AS quarter,
    'Q' || quarter AS quarter_name,
    year || '-' || quarter_name AS year_quarter_name
FROM main.job_postings_fact
ORDER BY month_start_date;

SELECT '=== Loading Skill Demand Monthly Dimension ===' AS info;

CREATE TABLE skills_mart.skill_demand_monthly_dim (
    skill_id INT,
    month_start_date DATE,
    job_title_short VARCHAR,
    record_count INT,
    job_work_from_home_bin INT,
    job_health_insurance_bin INT,
    job_no_degree_mention_bin INT,
    PRIMARY KEY (skill_id, month_start_date, job_title_short),
    FOREIGN KEY (skill_id) REFERENCES skills_mart.skills_dim(skill_id),
    FOREIGN KEY (month_start_date) REFERENCES skills_mart.date_month_dim(month_start_date)
);

INSERT INTO skills_mart.skill_demand_monthly_dim (
    skill_id,
    month_start_date,
    job_title_short,
    record_count,
    job_work_from_home_bin,
    job_health_insurance_bin,
    job_no_degree_mention_bin
)
WITH job_postings_prep AS (
    SELECT
        skill_id,
        DATE_TRUNC('month', jpf.job_posted_date) AS month_start_date,
        jpf.job_title_short,
        CASE 
            WHEN jpf.job_work_from_home = TRUE THEN 1
            ELSE 0
        END AS job_work_from_home_bin,
        CASE
            WHEN jpf.job_health_insurance = TRUE THEN 1
            ELSE 0
        END AS job_health_insurance_bin,
        CASE
            WHEN jpf.job_no_degree_mention = TRUE THEN 1
            ELSE 0
        END AS job_no_degree_mention_bin
    FROM main.job_postings_fact AS jpf
    INNER JOIN main.skills_job_dim AS sjd
        ON jpf.job_id = sjd.job_id
)
SELECT
    skill_id,
    month_start_date,
    job_title_short,
    COUNT(*) AS record_count,
    SUM(job_work_from_home_bin) AS remote_jobs_record_count,
    SUM(job_health_insurance_bin) AS has_health_insurance_record_count,
    SUM(job_no_degree_mention_bin) AS no_degree_mentioned_record_count
FROM job_postings_prep
GROUP BY ALL;

SELECT 'Skills Dimension' AS table_name, COUNT(*) AS record_count FROM skills_mart.skills_dim
UNION ALL
SELECT 'Date Month Dimension' AS table_name, COUNT(*) AS record_count FROM skills_mart.date_month_dim
UNION ALL
SELECT 'Skill Demand Monthly Dimension' AS table_name, COUNT(*) AS record_count FROM skills_mart.skill_demand_monthly_dim;

SELECT '=== Skills Dimension Sample ===' AS info;
SELECT * FROM skills_mart.skills_dim LIMIT 5;

SELECT '=== Date Month Dimension Sample ===' AS info;
SELECT * FROM skills_mart.date_month_dim LIMIT 5;

SELECT '=== Skill Demand Monthly Dimension Sample ===' AS info;
SELECT * FROM skills_mart.skill_demand_monthly_dim LIMIT 5;

