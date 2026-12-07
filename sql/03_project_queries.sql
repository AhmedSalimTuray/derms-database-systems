-- DERMS useful SQL queries

-- 1. View all students
SELECT * FROM students ORDER BY student_id;

-- 2. View all lecturers
SELECT * FROM lecturers ORDER BY lecturer_id;

-- 3. View all courses with assigned lecturer, where present
SELECT c.course_code, c.course_name, c.credit_hours,
       l.first_name AS lecturer_first_name, l.last_name AS lecturer_last_name
FROM courses c
LEFT JOIN lecturers l ON l.lecturer_id = c.lecturer_id
ORDER BY c.course_code;

-- 4. Enrollments with student and course details
SELECT e.enrollment_id, s.first_name, s.last_name,
       c.course_code, c.course_name, e.academic_year
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
JOIN courses c ON c.course_id = e.course_id
ORDER BY e.enrollment_id;

-- 5. Student result report
SELECT * FROM student_results_view
ORDER BY last_name, first_name, course_code;

-- 6. Count students
SELECT COUNT(*) AS total_students FROM students;

-- 7. Count courses
SELECT COUNT(*) AS total_courses FROM courses;

-- 8. Average examination score (returns NULL when no results exist)
SELECT ROUND(AVG(examination_score), 2) AS average_score FROM results;

-- 9. Results by course
SELECT c.course_code, c.course_name,
       COUNT(r.result_id) AS result_count,
       ROUND(AVG(r.examination_score),2) AS average_score
FROM courses c
JOIN enrollments e ON e.course_id=c.course_id
LEFT JOIN results r ON r.enrollment_id=e.enrollment_id
GROUP BY c.course_id, c.course_code, c.course_name
ORDER BY c.course_code;
