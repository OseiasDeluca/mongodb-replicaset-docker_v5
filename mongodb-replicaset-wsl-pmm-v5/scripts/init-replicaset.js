const cfg = {
  _id: "rs0",
  members: [
    { _id: 0, host: "mongo1:27017", priority: 2 },
    { _id: 1, host: "mongo2:27017", priority: 1 },
    { _id: 2, host: "mongo3:27017", priority: 1 },
  ],
};

try {
  const status = rs.status();
  if (status.ok === 1) {
    print("Replica set já inicializado: " + status.set);
    quit(0);
  }
} catch (e) {}

const result = rs.initiate(cfg);
printjson(result);

let attempts = 0;
while (attempts < 30) {
  try {
    const s = rs.status();
    const primary = s.members.find((m) => m.stateStr === "PRIMARY");
    if (primary) {
      print("PRIMARY eleito: " + primary.name);
      quit(0);
    }
  } catch (err) {}
  sleep(1000);
  attempts++;
}

print("AVISO: PRIMARY ainda não confirmado.");
quit(1);
