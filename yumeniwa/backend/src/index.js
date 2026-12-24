// main entrypoint responsible for importing and starting up the main application
// load db env etc etc
import { connectToMongoDB, disconnectFromMongoDB } from "./db/db.js";
let connectionInstance = connectToMongoDB();

// handle graceful termination
process.on("SIGTERM", async () => {
  await disconnectFromMongoDB();
  process.exit(0);
});
process.on("SIGINT", async () => {
  await disconnectFromMongoDB();
  process.exit(0);
});
console.log("connection instance is : ", connectionInstance);
