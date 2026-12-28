-- TMS_DB: Training Management System
-- Run in SQL Server Management Studio (SSMS).
-- This script creates the database and the seven tables from the supplied schema.
IF DB_ID(N'TMS_DB') IS NULL
    CREATE DATABASE TMS_DB;
GO
USE TMS_DB;
GO

-- Drop child tables first so the script can be rerun.
DROP TABLE IF EXISTS dbo.Assessment_Score;
DROP TABLE IF EXISTS dbo.Attendance;
DROP TABLE IF EXISTS dbo.Enrollment;
DROP TABLE IF EXISTS dbo.Batch;
DROP TABLE IF EXISTS dbo.Course;
DROP TABLE IF EXISTS dbo.Trainer;
DROP TABLE IF EXISTS dbo.Learner;
GO

CREATE TABLE dbo.Learner (
    learner_id INT NOT NULL PRIMARY KEY,
    learner_name VARCHAR(100) NOT NULL,
    age INT NULL,
    email VARCHAR(100) NULL
);
CREATE TABLE dbo.Trainer (
    trainer_id INT NOT NULL PRIMARY KEY,
    trainer_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100) NULL
);
CREATE TABLE dbo.Course (
    course_id INT NOT NULL PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    fee DECIMAL(10,2) NOT NULL
);
CREATE TABLE dbo.Batch (
    batch_id INT NOT NULL PRIMARY KEY,
    batch_name VARCHAR(100) NULL,
    course_id INT NULL,
    trainer_id INT NULL,
    CONSTRAINT FK_Batch_Course FOREIGN KEY (course_id) REFERENCES dbo.Course(course_id),
    CONSTRAINT FK_Batch_Trainer FOREIGN KEY (trainer_id) REFERENCES dbo.Trainer(trainer_id)
);
CREATE TABLE dbo.Enrollment (
    enrollment_id INT NOT NULL PRIMARY KEY,
    learner_id INT NULL,
    batch_id INT NULL,
    enrollment_date DATE NULL,
    CONSTRAINT FK_Enrollment_Learner FOREIGN KEY (learner_id) REFERENCES dbo.Learner(learner_id),
    CONSTRAINT FK_Enrollment_Batch FOREIGN KEY (batch_id) REFERENCES dbo.Batch(batch_id)
);
CREATE TABLE dbo.Attendance (
    attendance_id INT NOT NULL PRIMARY KEY,
    enrollment_id INT NULL,
    attendance_date DATE NULL,
    status VARCHAR(20) NULL,
    CONSTRAINT FK_Attendance_Enrollment FOREIGN KEY (enrollment_id) REFERENCES dbo.Enrollment(enrollment_id)
);
CREATE TABLE dbo.Assessment_Score (
    assessment_id INT NOT NULL PRIMARY KEY,
    enrollment_id INT NULL,
    score DECIMAL(5,2) NULL,
    CONSTRAINT FK_Assessment_Enrollment FOREIGN KEY (enrollment_id) REFERENCES dbo.Enrollment(enrollment_id)
);
GO
