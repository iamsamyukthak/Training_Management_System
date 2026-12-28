USE TMS_DB;
GO
CREATE OR ALTER PROCEDURE dbo.usp_AddEnrollment
    @EnrollmentID INT,
    @LearnerID INT,
    @BatchID INT,
    @EnrollmentDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.Learner WHERE learner_id = @LearnerID)
        THROW 50001, 'Learner ID does not exist.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.Batch WHERE batch_id = @BatchID)
        THROW 50002, 'Batch ID does not exist.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Enrollment WHERE enrollment_id = @EnrollmentID)
        THROW 50003, 'Enrollment ID already exists.', 1;
    IF EXISTS (SELECT 1 FROM dbo.Enrollment WHERE learner_id = @LearnerID AND batch_id = @BatchID)
        THROW 50004, 'Learner is already enrolled in this batch.', 1;

    INSERT INTO dbo.Enrollment(enrollment_id, learner_id, batch_id, enrollment_date)
    VALUES (@EnrollmentID, @LearnerID, @BatchID, @EnrollmentDate);

    SELECT 'Enrollment created successfully' AS message, @EnrollmentID AS enrollment_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RecordAttendance
    @AttendanceID INT,
    @EnrollmentID INT,
    @AttendanceDate DATE,
    @Status VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Status NOT IN ('Present','Absent','Late')
        THROW 50005, 'Status must be Present, Absent or Late.', 1;
    INSERT INTO dbo.Attendance(attendance_id, enrollment_id, attendance_date, status)
    VALUES (@AttendanceID, @EnrollmentID, @AttendanceDate, @Status);
    SELECT 'Attendance recorded successfully' AS message, @AttendanceID AS attendance_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RecordAssessmentScore
    @AssessmentID INT,
    @EnrollmentID INT,
    @Score DECIMAL(5,2)
AS
BEGIN
    SET NOCOUNT ON;
    IF @Score < 0 OR @Score > 100
        THROW 50006, 'Score must be between 0 and 100.', 1;
    INSERT INTO dbo.Assessment_Score(assessment_id, enrollment_id, score)
    VALUES (@AssessmentID, @EnrollmentID, @Score);
    SELECT 'Assessment score recorded successfully' AS message, @AssessmentID AS assessment_id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetLearnerProgress
    @LearnerID INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT l.learner_id, l.learner_name, c.course_name, b.batch_name,
           AVG(s.score) AS average_score,
           COUNT(a.attendance_id) AS attendance_records,
           SUM(CASE WHEN a.status IN ('Present','Late') THEN 1 ELSE 0 END) AS attended_records
    FROM dbo.Learner l
    LEFT JOIN dbo.Enrollment e ON e.learner_id = l.learner_id
    LEFT JOIN dbo.Batch b ON b.batch_id = e.batch_id
    LEFT JOIN dbo.Course c ON c.course_id = b.course_id
    LEFT JOIN dbo.Assessment_Score s ON s.enrollment_id = e.enrollment_id
    LEFT JOIN dbo.Attendance a ON a.enrollment_id = e.enrollment_id
    WHERE l.learner_id = @LearnerID
    GROUP BY l.learner_id, l.learner_name, c.course_name, b.batch_name;
END;
GO

-- Demonstrations (commented out to avoid inserting duplicate IDs on repeated runs):
-- EXEC dbo.usp_GetLearnerProgress @LearnerID = 1;
-- EXEC dbo.usp_AddEnrollment 1007, 2, 202, '2026-12-28';
-- EXEC dbo.usp_RecordAttendance 10, 1001, '2026-12-12', 'Present';
-- EXEC dbo.usp_RecordAssessmentScore 7, 1001, 94.00;
