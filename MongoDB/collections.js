// Run in mongosh. Creates the TMS_DB database collections.
use('TMS_DB');

const collectionNames = [
  'learners', 'trainers', 'courses', 'batches',
  'enrollments', 'attendance', 'assessment_scores'
];

collectionNames.forEach(name => {
  if (!db.getCollectionNames().includes(name)) {
    db.createCollection(name);
    print(`Created collection: ${name}`);
  } else {
    print(`Collection already exists: ${name}`);
  }
});

print('TMS_DB collections:');
printjson(db.getCollectionNames());
