USE TMS_DB;
GO
-- Trigger 1: validate assessment scores on INSERT and UPDATE.
CREATE OR ALTER TRIGGER dbo.trg_AssessmentScore_Validate
ON dbo.Assessment_Score
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted WHERE score IS NOT NULL AND (score < 0 OR score > 100))
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50011, 'Assessment score must be between 0 and 100.', 1;
    END;
END;
GO

-- Trigger 2: validate attendance status on INSERT and UPDATE.
CREATE OR ALTER TRIGGER dbo.trg_Attendance_ValidateStatus
ON dbo.Attendance
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted
               WHERE status IS NOT NULL AND status NOT IN ('Present','Absent','Late'))
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50012, 'Attendance status must be Present, Absent or Late.', 1;
    END;
END;
GO

-- Trigger 3: prevent duplicate learner enrollment in the same batch.
CREATE OR ALTER TRIGGER dbo.trg_Enrollment_PreventDuplicate
ON dbo.Enrollment
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM dbo.Enrollment e
        JOIN inserted i ON i.learner_id = e.learner_id AND i.batch_id = e.batch_id
        WHERE e.enrollment_id <> i.enrollment_id
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50013, 'Duplicate enrollment: learner already belongs to this batch.', 1;
    END;
END;
GO

-- Trigger demonstration queries (run separately; invalid examples are expected to fail):
-- INSERT INTO dbo.Assessment_Score VALUES (999,1001,150.00);
-- INSERT INTO dbo.Attendance VALUES (999,1001,'2026-12-28','Holiday');
-- INSERT INTO dbo.Enrollment VALUES (999,1,201,'2026-12-28');
