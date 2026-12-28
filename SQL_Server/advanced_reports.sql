USE TMS_DB;
GO
-- 1. Learners whose average assessment score is above the overall average.
SELECT l.learner_id, l.learner_name, AVG(s.score) AS average_score
FROM dbo.Learner l
JOIN dbo.Enrollment e ON e.learner_id = l.learner_id
JOIN dbo.Assessment_Score s ON s.enrollment_id = e.enrollment_id
GROUP BY l.learner_id, l.learner_name
HAVING AVG(s.score) > (SELECT AVG(score) FROM dbo.Assessment_Score);

-- 2. Rank learners by assessment score.
WITH LearnerScores AS (
    SELECT l.learner_id, l.learner_name, AVG(s.score) AS average_score
    FROM dbo.Learner l
    JOIN dbo.Enrollment e ON e.learner_id = l.learner_id
    JOIN dbo.Assessment_Score s ON s.enrollment_id = e.enrollment_id
    GROUP BY l.learner_id, l.learner_name
)
SELECT learner_id, learner_name, average_score,
       DENSE_RANK() OVER (ORDER BY average_score DESC) AS score_rank
FROM LearnerScores;

-- 3. Course-wise highest and lowest scores.
SELECT c.course_name, MAX(s.score) AS highest_score, MIN(s.score) AS lowest_score,
       AVG(s.score) AS average_score
FROM dbo.Course c
JOIN dbo.Batch b ON b.course_id = c.course_id
JOIN dbo.Enrollment e ON e.batch_id = b.batch_id
JOIN dbo.Assessment_Score s ON s.enrollment_id = e.enrollment_id
GROUP BY c.course_name;

-- 4. Learners with no attendance record.
SELECT l.learner_id, l.learner_name
FROM dbo.Learner l
WHERE EXISTS (SELECT 1 FROM dbo.Enrollment e WHERE e.learner_id = l.learner_id)
  AND NOT EXISTS (
      SELECT 1 FROM dbo.Enrollment e
      JOIN dbo.Attendance a ON a.enrollment_id = e.enrollment_id
      WHERE e.learner_id = l.learner_id
  );

-- 5. Attendance percentage per enrollment (Present counts as attended).
SELECT e.enrollment_id, l.learner_name,
       COUNT(a.attendance_id) AS total_records,
       SUM(CASE WHEN a.status IN ('Present','Late') THEN 1 ELSE 0 END) AS attended_records,
       CAST(100.0 * SUM(CASE WHEN a.status IN ('Present','Late') THEN 1 ELSE 0 END)
            / NULLIF(COUNT(a.attendance_id),0) AS DECIMAL(5,2)) AS attendance_percentage
FROM dbo.Enrollment e
JOIN dbo.Learner l ON l.learner_id = e.learner_id
LEFT JOIN dbo.Attendance a ON a.enrollment_id = e.enrollment_id
GROUP BY e.enrollment_id, l.learner_name;
GO
