// Add JSON Schema validation to MongoDB collections.
// Run after collections.js and before/after seed_data.js.
use('TMS_DB');

const validators = {
  learners: {$jsonSchema:{bsonType:'object',required:['_id','learner_name'],
    properties:{_id:{bsonType:'int'},learner_name:{bsonType:'string'},
      age:{bsonType:['int','null'],minimum:0},email:{bsonType:['string','null']}}}},
  trainers: {$jsonSchema:{bsonType:'object',required:['_id','trainer_name'],
    properties:{_id:{bsonType:'int'},trainer_name:{bsonType:'string'},
      specialization:{bsonType:['string','null']}}}},
  courses: {$jsonSchema:{bsonType:'object',required:['_id','course_name','fee'],
    properties:{_id:{bsonType:'int'},course_name:{bsonType:'string'},
      fee:{bsonType:['double','int','long','decimal'],minimum:0}}}},
  batches: {$jsonSchema:{bsonType:'object',required:['_id'],
    properties:{_id:{bsonType:'int'},batch_name:{bsonType:['string','null']},
      course_id:{bsonType:['int','null']},trainer_id:{bsonType:['int','null']}}}},
  enrollments: {$jsonSchema:{bsonType:'object',required:['_id'],
    properties:{_id:{bsonType:'int'},learner_id:{bsonType:['int','null']},
      batch_id:{bsonType:['int','null']},enrollment_date:{bsonType:['date','null']}}}},
  attendance: {$jsonSchema:{bsonType:'object',required:['_id'],
    properties:{_id:{bsonType:'int'},enrollment_id:{bsonType:['int','null']},
      attendance_date:{bsonType:['date','null']},
      status:{enum:['Present','Absent','Late',null]}}}},
  assessment_scores: {$jsonSchema:{bsonType:'object',required:['_id'],
    properties:{_id:{bsonType:'int'},enrollment_id:{bsonType:['int','null']},
      score:{bsonType:['double','int','long','decimal','null'],minimum:0,maximum:100}}}}
};

Object.entries(validators).forEach(([name, validator]) => {
  db.runCommand({collMod:name, validator, validationLevel:'strict', validationAction:'error'});
  print(`Validation applied: ${name}`);
});

print('Validation demo: valid score insert should succeed.');
db.assessment_scores.insertOne({_id:9001,enrollment_id:1001,score:99});
db.assessment_scores.deleteOne({_id:9001});

// Uncomment to test rejection (expected validation error):
// db.assessment_scores.insertOne({_id:9002,enrollment_id:1001,score:150});
