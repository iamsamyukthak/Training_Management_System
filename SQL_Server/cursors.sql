USE TMS_DB;
GO
-- Cursor demonstration: process each learner and print their average assessment score.
DECLARE @LearnerID INT, @LearnerName VARCHAR(100), @AverageScore DECIMAL(5,2);

DECLARE learner_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT l.learner_id, l.learner_name, CAST(AVG(s.score) AS DECIMAL(5,2))
FROM dbo.Learner l
LEFT JOIN dbo.Enrollment e ON e.learner_id = l.learner_id
LEFT JOIN dbo.Assessment_Score s ON s.enrollment_id = e.enrollment_id
GROUP BY l.learner_id, l.learner_name
ORDER BY l.learner_id;

OPEN learner_cursor;
FETCH NEXT FROM learner_cursor INTO @LearnerID, @LearnerName, @AverageScore;

WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT CONCAT('Learner ID: ', @LearnerID,
                 ' | Name: ', @LearnerName,
                 ' | Average score: ', COALESCE(CONVERT(VARCHAR(20), @AverageScore), 'No score'));
    FETCH NEXT FROM learner_cursor INTO @LearnerID, @LearnerName, @AverageScore;
END;

CLOSE learner_cursor;
DEALLOCATE learner_cursor;
GO
