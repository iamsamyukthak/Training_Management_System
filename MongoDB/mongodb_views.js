// MongoDB views are read-only aggregation views.
use('TMS_DB');

['vw_enrollment_details','vw_learner_performance','vw_batch_attendance_summary']
  .forEach(v => { if (db.getCollectionNames().includes(v)) db.getCollection(v).drop(); });

db.createView('vw_enrollment_details','enrollments',[
  {$lookup:{from:'learners',localField:'learner_id',foreignField:'_id',as:'learner'}},
  {$unwind:'$learner'},
  {$lookup:{from:'batches',localField:'batch_id',foreignField:'_id',as:'batch'}},
  {$unwind:'$batch'},
  {$lookup:{from:'courses',localField:'batch.course_id',foreignField:'_id',as:'course'}},
  {$unwind:'$course'},
  {$lookup:{from:'trainers',localField:'batch.trainer_id',foreignField:'_id',as:'trainer'}},
  {$unwind:{path:'$trainer',preserveNullAndEmptyArrays:true}},
  {$project:{_id:0,enrollment_id:'$_id',learner_name:'$learner.learner_name',
    batch_name:'$batch.batch_name',course_name:'$course.course_name',
    trainer_name:'$trainer.trainer_name',enrollment_date:1}}
]);

db.createView('vw_learner_performance','learners',[
  {$lookup:{from:'enrollments',localField:'_id',foreignField:'learner_id',as:'enrollments'}},
  {$lookup:{from:'assessment_scores',localField:'enrollments._id',foreignField:'enrollment_id',as:'scores'}},
  {$project:{_id:1,learner_name:1,total_enrollments:{$size:'$enrollments'},
    average_score:{$cond:[{$gt:[{$size:'$scores'},0]},{$avg:'$scores.score'},null]},
    highest_score:{$max:'$scores.score'}}}
]);

db.createView('vw_batch_attendance_summary','batches',[
  {$lookup:{from:'enrollments',localField:'_id',foreignField:'batch_id',as:'enrollments'}},
  {$lookup:{from:'attendance',localField:'enrollments._id',foreignField:'enrollment_id',as:'attendance_records'}},
  {$project:{_id:1,batch_name:1,total_records:{$size:'$attendance_records'},
    present_count:{$size:{$filter:{input:'$attendance_records',as:'a',cond:{$eq:['$$a.status','Present']}}}},
    absent_count:{$size:{$filter:{input:'$attendance_records',as:'a',cond:{$eq:['$$a.status','Absent']}}}},
    late_count:{$size:{$filter:{input:'$attendance_records',as:'a',cond:{$eq:['$$a.status','Late']}}}}}}
]);

print('Views created. Sample output:');
printjson(db.vw_enrollment_details.find().toArray());
printjson(db.vw_learner_performance.find().toArray());
printjson(db.vw_batch_attendance_summary.find().toArray());
