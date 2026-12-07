-- DERMS sample data
-- Run only after 01_create_schema.sql in a test database.
-- These are fictional demonstration records.

INSERT INTO students (first_name,last_name,gender,email,phone,registration_date)
VALUES
('Demo','Student One','Male','demo.student1@example.test','000000001','2026-10-01'),
('Demo','Student Two','Female','demo.student2@example.test','000000002','2026-10-02')
ON CONFLICT (email) DO NOTHING;

INSERT INTO lecturers (first_name,last_name,email,phone,department)
VALUES
('Demo','Lecturer','demo.lecturer@example.test','000000003','Information Technology')
ON CONFLICT (email) DO NOTHING;

INSERT INTO courses (course_code,course_name,credit_hours,lecturer_id)
SELECT 'DERMS101','Database Systems',3,lecturer_id
FROM lecturers WHERE email='demo.lecturer@example.test'
ON CONFLICT (course_code) DO NOTHING;

INSERT INTO enrollments (student_id,course_id,enrollment_date,academic_year)
SELECT s.student_id,c.course_id,CURRENT_DATE,'2026/2027'
FROM students s CROSS JOIN courses c
WHERE s.email='demo.student1@example.test' AND c.course_code='DERMS101'
ON CONFLICT (student_id,course_id,academic_year) DO NOTHING;

-- Add results only after the group's approved grade function has been configured.
-- INSERT INTO results (enrollment_id, examination_score, remarks)
-- SELECT enrollment_id, 75, 'Demonstration result'
-- FROM enrollments
-- WHERE academic_year='2026/2027';
