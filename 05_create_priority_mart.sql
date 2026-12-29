DROP SCHEMA IF EXISTS priority_mart CASCADE;

CREATE SCHEMA priority_mart;

SELECT '=== Loading Roles for Priority Mart ===' AS info;

CREATE OR REPLACE TABLE priority_mart.priority_roles (
    role_id INT PRIMARY KEY,
    role_name VARCHAR,
    priority_lvl INT
);

INSERT INTO priority_mart.priority_roles (role_id, role_name, priority_lvl)
VALUES
    (1, 'Data Engineer', 2),
    (2, 'Senior Data Engineer', 1),
    (3, 'Software Engineer', 3);

SELECT * FROM priority_mart.priority_roles;

SELECT '=== Loading Snapshot for Priority Mart ===' AS info;

CREATE TABLE IF NOT EXISTS priority_mart.priority_jobs_flat_snapshot (
    job_id INT PRIMARY KEY,
    job_title_short VARCHAR,
    company_name VARCHAR,
    job_posted_date TIMESTAMP,
    salary_year_avg DOUBLE,
    priority_lvl INT,
    updated_at TIMESTAMP
);

INSERT INTO priority_mart.priority_jobs_flat_snapshot (
    job_id,
    job_title_short,
    company_name,
    job_posted_date,
    salary_year_avg,
    priority_lvl,
    updated_at
)
SELECT
    jpf.job_id,
    jpf.job_title_short,
    cd.name AS company_name,
    jpf.job_posted_date,
    jpf.salary_year_avg,
    pr.priority_lvl,
    CURRENT_TIMESTAMP as updated_at
FROM
    main.job_postings_fact AS jpf
LEFT JOIN main.company_dim AS cd
    ON jpf.company_id = cd.company_id
INNER JOIN priority_mart.priority_roles AS pr
    ON pr.role_name = jpf.job_title_short;

SELECT
    job_title_short,
    COUNT(*) AS job_count,
    MIN(priority_lvl),
    MIN(updated_at)
FROM priority_mart.priority_jobs_flat_snapshot
GROUP BY job_title_short;