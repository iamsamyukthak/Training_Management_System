// Run in mongosh after seed_data.js.
use('TMS_DB');

print('\n1. Learners and their enrollments:');
printjson(db.enrollments.aggregate([
  {$lookup:{from:'learners',localField:'learner_id',foreignField:'_id',as:'learner'}},
  {$unwind:'$learner'},
  {$lookup:{from:'batches',localField:'batch_id',foreignField:'_id',as:'batch'}},
  {$unwind:'$batch'},
  {$lookup:{from:'courses',localField:'batch.course_id',foreignField:'_id',as:'course'}},
  {$unwind:'$course'},
  {$project:{_id:0,enrollment_id:'$_id',learner_name:'$learner.learner_name',
    batch_name:'$batch.batch_name',course_name:'$course.course_name',enrollment_date:1}}
]).toArray());

print('\n2. Batch-wise enrollment count:');
printjson(db.enrollments.aggregate([
  {$group:{_id:'$batch_id',learner_count:{$sum:1}}},
  {$lookup:{from:'batches',localField:'_id',foreignField:'_id',as:'batch'}},
  {$unwind:'$batch'},
  {$project:{_id:0,batch_name:'$batch.batch_name',learner_count:1}}
]).toArray());

print('\n3. Learner assessment performance:');
printjson(db.assessment_scores.aggregate([
  {$lookup:{from:'enrollments',localField:'enrollment_id',foreignField:'_id',as:'enrollment'}},
  {$unwind:'$enrollment'},
  {$lookup:{from:'learners',localField:'enrollment.learner_id',foreignField:'_id',as:'learner'}},
  {$unwind:'$learner'},
  {$project:{_id:0,learner_name:'$learner.learner_name',score:1,
    performance:{$switch:{branches:[
      {case:{$gte:['$score',85]},then:'Excellent'},
      {case:{$gte:['$score',70]},then:'Good'},
      {case:{$gte:['$score',50]},then:'Pass'}
    ],default:'Needs Improvement'}}}}
]).toArray());

print('\n4. Course enrollment and expected revenue:');
printjson(db.courses.aggregate([
  {$lookup:{from:'batches',localField:'_id',foreignField:'course_id',as:'batches'}},
  {$lookup:{from:'enrollments',localField:'batches._id',foreignField:'batch_id',as:'enrollments'}},
  {$project:{_id:0,course_name:1,fee:1,enrollment_count:{$size:'$enrollments'},
    expected_revenue:{$multiply:['$fee',{$size:'$enrollments'}]}}}
]).toArray());
