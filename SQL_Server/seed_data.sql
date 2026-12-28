USE TMS_DB;
GO
-- Clear data in dependency order, then insert predictable demonstration data.
DELETE FROM dbo.Assessment_Score;
DELETE FROM dbo.Attendance;
DELETE FROM dbo.Enrollment;
DELETE FROM dbo.Batch;
DELETE FROM dbo.Course;
DELETE FROM dbo.Trainer;
DELETE FROM dbo.Learner;
GO

INSERT INTO dbo.Learner (learner_id, learner_name, age, email) VALUES
(1,'Aarav Kumar',21,'aarav@example.com'),
(2,'Diya Sharma',22,'diya@example.com'),
(3,'Rohan Patel',20,'rohan@example.com'),
(4,'Meera Iyer',23,'meera@example.com'),
(5,'Kabir Singh',21,'kabir@example.com');

INSERT INTO dbo.Trainer (trainer_id, trainer_name, specialization) VALUES
(1,'Ananya Rao','SQL and Database'),
(2,'Vikram Nair','Python and Data Science'),
(3,'Priya Menon','Web Development');

INSERT INTO dbo.Course (course_id, course_name, fee) VALUES
(101,'SQL Server Fundamentals',8500.00),
(102,'Python Programming',10000.00),
(103,'Web Development',12000.00);

INSERT INTO dbo.Batch (batch_id, batch_name, course_id, trainer_id) VALUES
(201,'SQL-JAN-A',101,1),
(202,'PY-JAN-A',102,2),
(203,'WEB-JAN-A',103,3);

INSERT INTO dbo.Enrollment (enrollment_id, learner_id, batch_id, enrollment_date) VALUES
(1001,1,201,'2026-12-01'),
(1002,2,201,'2026-12-02'),
(1003,3,202,'2026-12-03'),
(1004,4,202,'2026-12-04'),
(1005,5,203,'2026-12-05'),
(1006,1,202,'2026-12-06');

INSERT INTO dbo.Attendance (attendance_id, enrollment_id, attendance_date, status) VALUES
(1,1001,'2026-12-10','Present'),
(2,1001,'2026-12-11','Present'),
(3,1002,'2026-12-10','Absent'),
(4,1002,'2026-12-11','Present'),
(5,1003,'2026-12-10','Present'),
(6,1003,'2026-12-11','Late'),
(7,1004,'2026-12-10','Present'),
(8,1005,'2026-12-10','Absent'),
(9,1006,'2026-12-10','Present');

INSERT INTO dbo.Assessment_Score (assessment_id, enrollment_id, score) VALUES
(1,1001,91.50),
(2,1002,78.00),
(3,1003,86.00),
(4,1004,72.50),
(5,1005,68.00),
(6,1006,88.50);
GO

-- Verify seed data.
SELECT 'Learner' AS table_name, COUNT(*) AS rows_inserted FROM dbo.Learner
UNION ALL SELECT 'Trainer', COUNT(*) FROM dbo.Trainer
UNION ALL SELECT 'Course', COUNT(*) FROM dbo.Course
UNION ALL SELECT 'Batch', COUNT(*) FROM dbo.Batch
UNION ALL SELECT 'Enrollment', COUNT(*) FROM dbo.Enrollment
UNION ALL SELECT 'Attendance', COUNT(*) FROM dbo.Attendance
UNION ALL SELECT 'Assessment_Score', COUNT(*) FROM dbo.Assessment_Score;
GO
