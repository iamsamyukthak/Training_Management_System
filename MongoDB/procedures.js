// MongoDB does not provide SQL Server-style stored procedures.
// These reusable mongosh JavaScript functions provide equivalent operations.
use('TMS_DB');

function addEnrollment(enrollmentId, learnerId, batchId, enrollmentDate) {
  if (!db.learners.findOne({_id:learnerId})) throw new Error('Learner ID does not exist');
  if (!db.batches.findOne({_id:batchId})) throw new Error('Batch ID does not exist');
  if (db.enrollments.findOne({_id:enrollmentId})) throw new Error('Enrollment ID already exists');
  if (db.enrollments.findOne({learner_id:learnerId,batch_id:batchId}))
    throw new Error('Learner is already enrolled in this batch');
  return db.enrollments.insertOne({_id:enrollmentId,learner_id:learnerId,
    batch_id:batchId,enrollment_date:new Date(enrollmentDate)});
}

function recordAttendance(attendanceId, enrollmentId, attendanceDate, status) {
  if (!['Present','Absent','Late'].includes(status))
    throw new Error('Status must be Present, Absent or Late');
  if (!db.enrollments.findOne({_id:enrollmentId})) throw new Error('Enrollment does not exist');
  return db.attendance.insertOne({_id:attendanceId,enrollment_id:enrollmentId,
    attendance_date:new Date(attendanceDate),status});
}

function recordAssessmentScore(assessmentId, enrollmentId, score) {
  if (score < 0 || score > 100) throw new Error('Score must be between 0 and 100');
  if (!db.enrollments.findOne({_id:enrollmentId})) throw new Error('Enrollment does not exist');
  return db.assessment_scores.insertOne({_id:assessmentId,enrollment_id:enrollmentId,score});
}

function getLearnerProgress(learnerId) {
  return db.enrollments.aggregate([
    {$match:{learner_id:learnerId}},
    {$lookup:{from:'batches',localField:'batch_id',foreignField:'_id',as:'batch'}},
    {$unwind:'$batch'},
    {$lookup:{from:'courses',localField:'batch.course_id',foreignField:'_id',as:'course'}},
    {$unwind:'$course'},
    {$lookup:{from:'assessment_scores',localField:'_id',foreignField:'enrollment_id',as:'scores'}},
    {$project:{_id:0,enrollment_id:'$_id',course_name:'$course.course_name',
      average_score:{$avg:'$scores.score'}}}
  ]).toArray();
}

// Demonstration: read existing learner progress.
// To test inserts, use unused IDs and uncomment a call below.
printjson(getLearnerProgress(1));
// addEnrollment(1007, 2, 202, '2026-12-28');
// recordAttendance(10, 1001, '2026-12-12', 'Present');
// recordAssessmentScore(7, 1001, 94);
