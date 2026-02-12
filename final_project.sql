-- =========================================
-- Resume Shortlisting Bias Analyzer Project
-- =========================================

-- =========================================
-- CREATE DATABASE
-- =========================================
CREATE DATABASE resume_bias;
USE resume_bias;

-- =========================================
-- TABLE CREATION
-- =========================================

CREATE TABLE candidates (
    candidate_id INT PRIMARY KEY,
    gender VARCHAR(10),
    graduation_year INT,
    college_tier VARCHAR(10),
    years_experience INT CHECK (years_experience >= 0)
);

CREATE TABLE skills (
    skill_id INT PRIMARY KEY,
    skill_name VARCHAR(50)
);

CREATE TABLE candidate_skills (
    candidate_id INT,
    skill_id INT,
    skill_level VARCHAR(20),
    FOREIGN KEY (candidate_id) REFERENCES candidates(candidate_id),
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id)
);

CREATE TABLE jobs (
    job_id INT PRIMARY KEY,
    role VARCHAR(50),
    min_experience INT
);

CREATE TABLE applications (
    application_id INT PRIMARY KEY,
    candidate_id INT,
    job_id INT,
    applied_date DATE,
    shortlisted VARCHAR(5),
    rejection_reason VARCHAR(50),
    FOREIGN KEY (candidate_id) REFERENCES candidates(candidate_id),
    FOREIGN KEY (job_id) REFERENCES jobs(job_id)
);

-- =========================================
-- DATA INSERTION
-- =========================================

-- Insert Skills
INSERT INTO skills VALUES
(1,'SQL'),
(2,'Python'),
(3,'Java'),
(4,'Excel'),
(5,'Power BI'),
(6,'Machine Learning'),
(7,'Communication'),
(8,'Data Structures');

-- Insert Candidates
INSERT INTO candidates VALUES
(1,'F',2024,'Tier-1',1),
(2,'M',2023,'Tier-3',2),
(3,'F',2022,'Tier-2',3),
(4,'M',2024,'Tier-3',1),
(5,'F',2021,'Tier-1',4),
(6,'M',2022,'Tier-2',2),
(7,'F',2023,'Tier-3',3),
(8,'M',2024,'Tier-1',0);

-- Insert Candidate Skills
INSERT INTO candidate_skills VALUES
(1,1,'advanced'),
(1,2,'intermediate'),
(2,1,'advanced'),
(2,2,'advanced'),
(2,4,'intermediate'),
(3,1,'advanced'),
(3,5,'advanced'),
(4,2,'intermediate'),
(5,1,'advanced'),
(5,6,'advanced'),
(6,3,'intermediate'),
(7,1,'advanced'),
(7,2,'intermediate'),
(8,8,'advanced');

-- Insert Jobs
INSERT INTO jobs VALUES
(1,'Data Analyst',1),
(2,'Software Engineer',2),
(3,'Business Analyst',1);

-- Insert Applications
INSERT INTO applications VALUES
(1,1,1,'2025-01-10','yes',NULL),
(2,2,1,'2025-01-11','no','college'),
(3,3,1,'2025-01-12','yes',NULL),
(4,4,1,'2025-01-12','no','experience'),
(5,5,2,'2025-01-15','yes',NULL),
(6,6,2,'2025-01-15','no','skills'),
(7,7,1,'2025-01-18','no','college'),
(8,8,3,'2025-01-20','yes',NULL);

-- =========================================
-- ANALYSIS QUERIES
-- =========================================

-- College Tier Bias
SELECT 
    c.college_tier,
    COUNT(*) AS total_applicants,
    SUM(CASE WHEN a.shortlisted = 'yes' THEN 1 ELSE 0 END) AS shortlisted_count,
    ROUND(
        (SUM(CASE WHEN a.shortlisted = 'yes' THEN 1 ELSE 0 END) / COUNT(*)) * 100,
        2
    ) AS shortlist_percentage
FROM candidates c
JOIN applications a ON c.candidate_id = a.candidate_id
GROUP BY c.college_tier;

-- Skill vs Decision
SELECT 
    c.candidate_id,
    c.college_tier,
    COUNT(cs.skill_id) AS skill_count,
    a.shortlisted
FROM candidates c
JOIN candidate_skills cs ON c.candidate_id = cs.candidate_id
JOIN applications a ON c.candidate_id = a.candidate_id
GROUP BY c.candidate_id, c.college_tier, a.shortlisted
ORDER BY skill_count DESC;

-- Experience Analysis
SELECT 
    c.years_experience,
    COUNT(*) AS total_applicants,
    SUM(CASE WHEN a.shortlisted = 'yes' THEN 1 ELSE 0 END) AS shortlisted,
    ROUND(
        (SUM(CASE WHEN a.shortlisted = 'yes' THEN 1 ELSE 0 END) / COUNT(*)) * 100,
        2
    ) AS shortlist_percentage
FROM candidates c
JOIN applications a ON c.candidate_id = a.candidate_id
GROUP BY c.years_experience
ORDER BY c.years_experience DESC;
-- =========================================
-- ADVANCED ANALYSIS (Window Function)
-- =========================================

SELECT 
    c.candidate_id,
    c.college_tier,
    COUNT(cs.skill_id) AS skill_count,
    RANK() OVER (ORDER BY COUNT(cs.skill_id) DESC) AS skill_rank
FROM candidates c
JOIN candidate_skills cs ON c.candidate_id = cs.candidate_id
GROUP BY c.candidate_id, c.college_tier;
