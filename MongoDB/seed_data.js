// Run after collections.js: mongosh "mongodb://localhost:27017/TMS_DB" seed_data.js
use('TMS_DB');

// Replace demo data so repeated runs produce the same output.
['assessment_scores','attendance','enrollments','batches','courses','trainers','learners']
  .forEach(name => db.getCollection(name).deleteMany({}));

db.learners.insertMany([
  {_id:1, learner_name:'Aarav Kumar', age:21, email:'aarav@example.com'},
  {_id:2, learner_name:'Diya Sharma', age:22, email:'diya@example.com'},
  {_id:3, learner_name:'Rohan Patel', age:20, email:'rohan@example.com'},
  {_id:4, learner_name:'Meera Iyer', age:23, email:'meera@example.com'},
  {_id:5, learner_name:'Kabir Singh', age:21, email:'kabir@example.com'}
]);
db.trainers.insertMany([
  {_id:1, trainer_name:'Ananya Rao', specialization:'SQL and Database'},
  {_id:2, trainer_name:'Vikram Nair', specialization:'Python and Data Science'},
  {_id:3, trainer_name:'Priya Menon', specialization:'Web Development'}
]);
db.courses.insertMany([
  {_id:101, course_name:'SQL Server Fundamentals', fee:8500},
  {_id:102, course_name:'Python Programming', fee:10000},
  {_id:103, course_name:'Web Development', fee:12000}
]);
db.batches.insertMany([
  {_id:201, batch_name:'SQL-JAN-A', course_id:101, trainer_id:1},
  {_id:202, batch_name:'PY-JAN-A', course_id:102, trainer_id:2},
  {_id:203, batch_name:'WEB-JAN-A', course_id:103, trainer_id:3}
]);
db.enrollments.insertMany([
  {_id:1001, learner_id:1, batch_id:201, enrollment_date:ISODate('2026-12-01')},
  {_id:1002, learner_id:2, batch_id:201, enrollment_date:ISODate('2026-12-02')},
  {_id:1003, learner_id:3, batch_id:202, enrollment_date:ISODate('2026-12-03')},
  {_id:1004, learner_id:4, batch_id:202, enrollment_date:ISODate('2026-12-04')},
  {_id:1005, learner_id:5, batch_id:203, enrollment_date:ISODate('2026-12-05')},
  {_id:1006, learner_id:1, batch_id:202, enrollment_date:ISODate('2026-12-06')}
]);
db.attendance.insertMany([
  {_id:1,enrollment_id:1001,attendance_date:ISODate('2026-12-10'),status:'Present'},
  {_id:2,enrollment_id:1001,attendance_date:ISODate('2026-12-11'),status:'Present'},
  {_id:3,enrollment_id:1002,attendance_date:ISODate('2026-12-10'),status:'Absent'},
  {_id:4,enrollment_id:1002,attendance_date:ISODate('2026-12-11'),status:'Present'},
  {_id:5,enrollment_id:1003,attendance_date:ISODate('2026-12-10'),status:'Present'},
  {_id:6,enrollment_id:1003,attendance_date:ISODate('2026-12-11'),status:'Late'},
  {_id:7,enrollment_id:1004,attendance_date:ISODate('2026-12-10'),status:'Present'},
  {_id:8,enrollment_id:1005,attendance_date:ISODate('2026-12-10'),status:'Absent'},
  {_id:9,enrollment_id:1006,attendance_date:ISODate('2026-12-10'),status:'Present'}
]);
db.assessment_scores.insertMany([
  {_id:1,enrollment_id:1001,score:91.5},
  {_id:2,enrollment_id:1002,score:78},
  {_id:3,enrollment_id:1003,score:86},
  {_id:4,enrollment_id:1004,score:72.5},
  {_id:5,enrollment_id:1005,score:68},
  {_id:6,enrollment_id:1006,score:88.5}
]);

print('Seed data inserted. Counts:');
['learners','trainers','courses','batches','enrollments','attendance','assessment_scores']
  .forEach(name => print(`${name}: ${db.getCollection(name).countDocuments()}`));
