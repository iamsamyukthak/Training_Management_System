USE TMS_DB;
GO
CREATE OR ALTER FUNCTION dbo.fn_EnrollmentCountForCourse (@CourseID INT)
RETURNS INT
AS
BEGIN
    DECLARE @Total INT;
    SELECT @Total = COUNT(e.enrollment_id)
    FROM dbo.Batch b
    LEFT JOIN dbo.Enrollment e ON e.batch_id = b.batch_id
    WHERE b.course_id = @CourseID;
    RETURN ISNULL(@Total,0);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_LearnerAverageScore (@LearnerID INT)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @Average DECIMAL(5,2);
    SELECT @Average = AVG(s.score)
    FROM dbo.Enrollment e
    JOIN dbo.Assessment_Score s ON s.enrollment_id = e.enrollment_id
    WHERE e.learner_id = @LearnerID;
    RETURN @Average;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_LearnerCourseReport (@LearnerID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT e.enrollment_id, l.learner_name, c.course_name, b.batch_name,
           e.enrollment_date, s.score
    FROM dbo.Enrollment e
    JOIN dbo.Learner l ON l.learner_id = e.learner_id
    JOIN dbo.Batch b ON b.batch_id = e.batch_id
    JOIN dbo.Course c ON c.course_id = b.course_id
    LEFT JOIN dbo.Assessment_Score s ON s.enrollment_id = e.enrollment_id
    WHERE e.learner_id = @LearnerID
);
GO

-- Demonstrate functions.
SELECT dbo.fn_EnrollmentCountForCourse(101) AS SQL_Course_Enrollment_Count;
SELECT dbo.fn_LearnerAverageScore(1) AS Learner_1_Average_Score;
SELECT * FROM dbo.fn_LearnerCourseReport(1);
GO
