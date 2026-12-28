USE TMS_DB;
GO
-- 1. Display all learners.
SELECT * FROM dbo.Learner ORDER BY learner_id;

-- 2. Learners with their enrolled batch and course.
SELECT e.enrollment_id, l.learner_name, b.batch_name, c.course_name, e.enrollment_date
FROM dbo.Enrollment e
JOIN dbo.Learner l ON l.learner_id = e.learner_id
JOIN dbo.Batch b ON b.batch_id = e.batch_id
JOIN dbo.Course c ON c.course_id = b.course_id
ORDER BY e.enrollment_id;

-- 3. Batch-wise learner count.
SELECT b.batch_id, b.batch_name, c.course_name, COUNT(e.enrollment_id) AS learner_count
FROM dbo.Batch b
LEFT JOIN dbo.Course c ON c.course_id = b.course_id
LEFT JOIN dbo.Enrollment e ON e.batch_id = b.batch_id
GROUP BY b.batch_id, b.batch_name, c.course_name
ORDER BY b.batch_id;

-- 4. Attendance summary per learner.
SELECT l.learner_id, l.learner_name,
       SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) AS present_days,
       SUM(CASE WHEN a.status = 'Absent' THEN 1 ELSE 0 END) AS absent_days,
       SUM(CASE WHEN a.status = 'Late' THEN 1 ELSE 0 END) AS late_days,
       COUNT(a.attendance_id) AS recorded_days
FROM dbo.Learner l
LEFT JOIN dbo.Enrollment e ON e.learner_id = l.learner_id
LEFT JOIN dbo.Attendance a ON a.enrollment_id = e.enrollment_id
GROUP BY l.learner_id, l.learner_name
ORDER BY l.learner_id;

-- 5. Assessment score report.
SELECT l.learner_name, c.course_name, s.score,
       CASE WHEN s.score >= 85 THEN 'Excellent'
            WHEN s.score >= 70 THEN 'Good'
            WHEN s.score >= 50 THEN 'Pass'
            ELSE 'Needs Improvement' END AS performance
FROM dbo.Assessment_Score s
JOIN dbo.Enrollment e ON e.enrollment_id = s.enrollment_id
JOIN dbo.Learner l ON l.learner_id = e.learner_id
JOIN dbo.Batch b ON b.batch_id = e.batch_id
JOIN dbo.Course c ON c.course_id = b.course_id
ORDER BY s.score DESC;

-- 6. Course revenue based on enrollments.
SELECT c.course_id, c.course_name, c.fee,
       COUNT(e.enrollment_id) AS enrollment_count,
       c.fee * COUNT(e.enrollment_id) AS expected_revenue
FROM dbo.Course c
LEFT JOIN dbo.Batch b ON b.course_id = c.course_id
LEFT JOIN dbo.Enrollment e ON e.batch_id = b.batch_id
GROUP BY c.course_id, c.course_name, c.fee
ORDER BY expected_revenue DESC;
GO
