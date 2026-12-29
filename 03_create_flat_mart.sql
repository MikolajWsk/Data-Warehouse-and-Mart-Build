CREATE SCHEMA IF NOT EXISTS flat_mart;

SELECT '=== Loading Flat Mart ===' AS info;

CREATE OR REPLACE TABLE flat_mart.job_postings AS
SELECT
    jpf.*,
    cd.name,
    ARRAY_AGG(
        STRUCT_PACK(
            skill:=sd.name,
            type:=sd.type
        ) ORDER BY sd.name
    ) AS skills
FROM main.job_postings_fact AS jpf
LEFT JOIN main.company_dim AS cd
    ON cd.company_id = jpf.company_id
LEFT JOIN main.skills_job_dim AS sjd
    ON sjd.job_id = jpf.job_id
LEFT JOIN main.skills_dim AS sd
    ON sjd.skill_id = sd.skill_id
GROUP BY ALL;

SELECT 'Flat Mart Job Postings', COUNT(*) AS record_count FROM flat_mart.job_postings;

SELECT '=== Flat Mart Sample ===' AS info;
SELECT * FROM flat_mart.job_postings LIMIT 5;