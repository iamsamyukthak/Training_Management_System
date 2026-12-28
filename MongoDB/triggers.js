// MongoDB has no built-in SQL-style triggers.
// Change Streams provide event-driven behaviour when MongoDB runs as a replica set
// (or supported sharded cluster). This is a demonstration listener.
use('TMS_DB');

print('Starting change stream on assessment_scores.');
print('Insert/update/delete an assessment score from another mongosh window to see events.');
print('Press Ctrl+C to stop.');

const changeStream = db.assessment_scores.watch([], {fullDocument:'updateLookup'});
while (changeStream.hasNext()) {
  const change = changeStream.next();
  print('Assessment change event:');
  printjson(change);
}
