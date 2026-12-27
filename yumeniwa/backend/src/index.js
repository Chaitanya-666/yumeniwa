// main entrypoint responsible for importing and starting up the main application
// load db env etc etc
import app from "./app.js";
import { connectToMongoDB, disconnectFromMongoDB } from "./db/db.js";
connectToMongoDB();

// handle graceful termination
process.on("SIGTERM", async () => {
  await disconnectFromMongoDB();
  process.exit(0);
});
process.on("SIGINT", async () => {
  await disconnectFromMongoDB();
  process.exit(0);
});
process.on("uncaughtException", (err) => {
  console.error("uncaughtException arose fatal : ", err);
  process.exit(1);
});

process.on("unhandledRejection", (err) => {
  console.error("unhandledRejection arose fatal ", err);
  process.exit(1);
});
console.log("now starting application");

app.listen(process.env.APP_PORT, () => {
  console.log("app is successfully listening on port", process.env.APP_PORT);
});
