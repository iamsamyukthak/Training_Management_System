USE TMS_DB;
GO
CREATE OR ALTER VIEW dbo.vw_EnrollmentDetails
AS
SELECT e.enrollment_id, e.enrollment_date, l.learner_id, l.learner_name,
       b.batch_id, b.batch_name, c.course_id, c.course_name, c.fee,
       t.trainer_name
FROM dbo.Enrollment e
LEFT JOIN dbo.Learner l ON l.learner_id = e.learner_id
LEFT JOIN dbo.Batch b ON b.batch_id = e.batch_id
LEFT JOIN dbo.Course c ON c.course_id = b.course_id
LEFT JOIN dbo.Trainer t ON t.trainer_id = b.trainer_id;
GO

CREATE OR ALTER VIEW dbo.vw_LearnerPerformance
AS
SELECT l.learner_id, l.learner_name,
       COUNT(DISTINCT e.enrollment_id) AS total_enrollments,
       CAST(AVG(s.score) AS DECIMAL(5,2)) AS average_score,
       MAX(s.score) AS highest_score
FROM dbo.Learner l
LEFT JOIN dbo.Enrollment e ON e.learner_id = l.learner_id
LEFT JOIN dbo.Assessment_Score s ON s.enrollment_id = e.enrollment_id
GROUP BY l.learner_id, l.learner_name;
GO

CREATE OR ALTER VIEW dbo.vw_BatchAttendanceSummary
AS
SELECT b.batch_id, b.batch_name, COUNT(a.attendance_id) AS attendance_records,
       SUM(CASE WHEN a.status = 'Present' THEN 1 ELSE 0 END) AS present_count,
       SUM(CASE WHEN a.status = 'Absent' THEN 1 ELSE 0 END) AS absent_count,
       SUM(CASE WHEN a.status = 'Late' THEN 1 ELSE 0 END) AS late_count
FROM dbo.Batch b
LEFT JOIN dbo.Enrollment e ON e.batch_id = b.batch_id
LEFT JOIN dbo.Attendance a ON a.enrollment_id = e.enrollment_id
GROUP BY b.batch_id, b.batch_name;
GO

-- Demonstrate the views.
SELECT * FROM dbo.vw_EnrollmentDetails;
SELECT * FROM dbo.vw_LearnerPerformance;
SELECT * FROM dbo.vw_BatchAttendanceSummary;
GO
