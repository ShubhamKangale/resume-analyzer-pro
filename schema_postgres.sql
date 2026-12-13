-- ============================================================
-- AI Resume Analyzer - Database Schema (PostgreSQL / Supabase)
-- Run this in Supabase -> SQL Editor.
-- If asked about Row Level Security, choose "Run and enable RLS".
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
    user_id        SERIAL PRIMARY KEY,
    name           VARCHAR(100) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    password_hash  VARCHAR(255) NOT NULL,
    role           VARCHAR(10) NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin')),
    email_verified SMALLINT NOT NULL DEFAULT 0,
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS resumes (
    resume_id       SERIAL PRIMARY KEY,
    user_id         INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    file_name       VARCHAR(255) NOT NULL,
    file_path       VARCHAR(255) NOT NULL,
    extracted_text  TEXT,
    uploaded_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS job_descriptions (
    jd_id       SERIAL PRIMARY KEY,
    user_id     INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    jd_title    VARCHAR(150),
    jd_text     TEXT NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS skills_master (
    skill_id    SERIAL PRIMARY KEY,
    skill_name  VARCHAR(100) NOT NULL UNIQUE,
    category    VARCHAR(50) DEFAULT 'General'
);

CREATE TABLE IF NOT EXISTS analysis_results (
    result_id       SERIAL PRIMARY KEY,
    resume_id       INT NOT NULL REFERENCES resumes(resume_id) ON DELETE CASCADE,
    jd_id           INT NOT NULL REFERENCES job_descriptions(jd_id) ON DELETE CASCADE,
    match_score     DOUBLE PRECISION NOT NULL,
    matched_skills  TEXT,
    missing_skills  TEXT,
    suggestions     TEXT,
    analyzed_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS ai_feature_results (
    id          SERIAL PRIMARY KEY,
    result_id   INT NOT NULL REFERENCES analysis_results(result_id) ON DELETE CASCADE,
    feature     VARCHAR(40) NOT NULL,
    output_json TEXT NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_result_feature UNIQUE (result_id, feature)
);

INSERT INTO skills_master (skill_name, category) VALUES
('Python', 'Programming'), ('Java', 'Programming'), ('JavaScript', 'Programming'),
('HTML', 'Programming'), ('CSS', 'Programming'), ('SQL', 'Programming'),
('MySQL', 'Database'), ('MongoDB', 'Database'), ('PostgreSQL', 'Database'),
('Flask', 'Framework'), ('Django', 'Framework'), ('React', 'Framework'),
('Node.js', 'Framework'), ('REST API', 'Concept'), ('Git', 'Tool'),
('Docker', 'Tool'), ('AWS', 'Cloud'), ('Azure', 'Cloud'), ('Machine Learning', 'AI/ML'),
('Natural Language Processing', 'AI/ML'), ('spaCy', 'AI/ML'), ('NLTK', 'AI/ML'),
('Data Structures', 'Core CS'), ('Algorithms', 'Core CS'), ('Object Oriented Programming', 'Core CS'),
('Communication', 'Soft Skill'), ('Teamwork', 'Soft Skill'), ('Problem Solving', 'Soft Skill'),
('Leadership', 'Soft Skill'), ('Project Management', 'Soft Skill')
ON CONFLICT (skill_name) DO NOTHING;

-- Enable RLS on every table (blocks Supabase public API keys; the Flask app
-- connects as the database owner and is not affected).
ALTER TABLE users              ENABLE ROW LEVEL SECURITY;
ALTER TABLE resumes            ENABLE ROW LEVEL SECURITY;
ALTER TABLE job_descriptions   ENABLE ROW LEVEL SECURITY;
ALTER TABLE skills_master      ENABLE ROW LEVEL SECURITY;
ALTER TABLE analysis_results   ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_feature_results ENABLE ROW LEVEL SECURITY;
