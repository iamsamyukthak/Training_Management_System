// MongoDB cursor demonstration.
use('TMS_DB');

print('Learner cursor:');
const learnerCursor = db.learners.find().sort({_id:1});
while (learnerCursor.hasNext()) {
  const learner = learnerCursor.next();
  const count = db.enrollments.countDocuments({learner_id:learner._id});
  print(`Learner: ${learner.learner_name} | Enrollment count: ${count}`);
}

print('\nAssessment cursor:');
const scoreCursor = db.assessment_scores.find().sort({_id:1});
scoreCursor.forEach(doc => {
  print(`Assessment ID: ${doc._id} | Enrollment ID: ${doc.enrollment_id} | Score: ${doc.score}`);
});
