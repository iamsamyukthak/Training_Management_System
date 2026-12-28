// Additional aggregation pipelines for TMS_DB.
use('TMS_DB');

print('\n1. Top scoring learners:');
printjson(db.assessment_scores.aggregate([
  {$lookup:{from:'enrollments',localField:'enrollment_id',foreignField:'_id',as:'e'}},
  {$unwind:'$e'},
  {$lookup:{from:'learners',localField:'e.learner_id',foreignField:'_id',as:'l'}},
  {$unwind:'$l'},
  {$group:{_id:'$l._id',learner_name:{$first:'$l.learner_name'},average_score:{$avg:'$score'}}},
  {$sort:{average_score:-1}}
]).toArray());

print('\n2. Attendance percentage by learner:');
printjson(db.attendance.aggregate([
  {$lookup:{from:'enrollments',localField:'enrollment_id',foreignField:'_id',as:'e'}},
  {$unwind:'$e'},
  {$lookup:{from:'learners',localField:'e.learner_id',foreignField:'_id',as:'l'}},
  {$unwind:'$l'},
  {$group:{_id:'$l._id',learner_name:{$first:'$l.learner_name'},
    total:{$sum:1},attended:{$sum:{$cond:[{$in:['$status',['Present','Late']]},1,0]}}}},
  {$project:{learner_name:1,total:1,attended:1,
    attendance_percentage:{$round:[{$multiply:[100,{$divide:['$attended','$total']}]},2]}}}
]).toArray());

print('\n3. Course-wise average score:');
printjson(db.assessment_scores.aggregate([
  {$lookup:{from:'enrollments',localField:'enrollment_id',foreignField:'_id',as:'e'}},
  {$unwind:'$e'},
  {$lookup:{from:'batches',localField:'e.batch_id',foreignField:'_id',as:'b'}},
  {$unwind:'$b'},
  {$lookup:{from:'courses',localField:'b.course_id',foreignField:'_id',as:'c'}},
  {$unwind:'$c'},
  {$group:{_id:'$c.course_name',average_score:{$avg:'$score'},
    highest_score:{$max:'$score'},lowest_score:{$min:'$score'},assessment_count:{$sum:1}}}
]).toArray());

print('\n4. Enrollment count per trainer:');
printjson(db.batches.aggregate([
  {$lookup:{from:'enrollments',localField:'_id',foreignField:'batch_id',as:'e'}},
  {$lookup:{from:'trainers',localField:'trainer_id',foreignField:'_id',as:'t'}},
  {$unwind:{path:'$t',preserveNullAndEmptyArrays:true}},
  {$group:{_id:'$t.trainer_name',batch_count:{$sum:1},learner_count:{$sum:{$size:'$e'}}}}
]).toArray());
