-- DERMS PostgreSQL schema starter
-- IMPORTANT: Review against the group's existing derms_database before running.
-- Run in a NEW/EMPTY database for a clean installation. Do not run blindly on live data.

CREATE TABLE IF NOT EXISTS students (
    student_id SERIAL PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    gender VARCHAR(10) NOT NULL CHECK (gender IN ('Male', 'Female')),
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(30),
    date_of_birth DATE,
    registration_date DATE DEFAULT CURRENT_DATE
);

CREATE TABLE IF NOT EXISTS lecturers (
    lecturer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(30),
    department VARCHAR(120)
);

CREATE TABLE IF NOT EXISTS courses (
    course_id SERIAL PRIMARY KEY,
    course_code VARCHAR(30) NOT NULL UNIQUE,
    course_name VARCHAR(150) NOT NULL,
    credit_hours INTEGER NOT NULL CHECK (credit_hours > 0),
    lecturer_id INTEGER REFERENCES lecturers(lecturer_id) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
    course_id INTEGER NOT NULL REFERENCES courses(course_id) ON DELETE CASCADE,
    enrollment_date DATE DEFAULT CURRENT_DATE,
    academic_year VARCHAR(20) NOT NULL,
    CONSTRAINT uq_student_course_year UNIQUE (student_id, course_id, academic_year)
);

CREATE TABLE IF NOT EXISTS results (
    result_id SERIAL PRIMARY KEY,
    enrollment_id INTEGER NOT NULL REFERENCES enrollments(enrollment_id) ON DELETE CASCADE,
    examination_score NUMERIC(5,2) NOT NULL CHECK (examination_score >= 0 AND examination_score <= 100),
    grade VARCHAR(5),
    remarks VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS system_users (
    user_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    username VARCHAR(80) NOT NULL UNIQUE,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    password_salt TEXT NOT NULL,
    role VARCHAR(40) NOT NULL CHECK (role IN ('Administrator', 'Examination Officer', 'Lecturer')),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_student_email ON students(email);
CREATE INDEX IF NOT EXISTS idx_student_name ON students(last_name, first_name);
CREATE INDEX IF NOT EXISTS idx_course_code ON courses(course_code);

-- Grade boundaries were not provided in the project notes.
-- Before enabling this function/trigger, replace the CASE thresholds below
-- with the exact boundaries already used by the group's application/database.
CREATE OR REPLACE FUNCTION calculate_grade(score NUMERIC)
RETURNS VARCHAR(5)
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION 'Set the approved DERMS grade boundaries in calculate_grade() before use. Score supplied: %', score;
END;
$$;

CREATE OR REPLACE FUNCTION set_result_grade()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.grade := calculate_grade(NEW.examination_score);
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_set_result_grade ON results;
CREATE TRIGGER trg_set_result_grade
BEFORE INSERT OR UPDATE OF examination_score
ON results
FOR EACH ROW
EXECUTE FUNCTION set_result_grade();

-- A view for student/course/result reporting.
CREATE OR REPLACE VIEW student_results_view AS
SELECT
    s.student_id,
    s.first_name,
    s.last_name,
    c.course_code,
    c.course_name,
    e.academic_year,
    r.result_id,
    r.examination_score,
    r.grade,
    r.remarks
FROM students s
JOIN enrollments e ON e.student_id = s.student_id
JOIN courses c ON c.course_id = e.course_id
LEFT JOIN results r ON r.enrollment_id = e.enrollment_id;

-- Sample data is intentionally kept in a separate file.
