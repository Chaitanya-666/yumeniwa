import mongoose from "mongoose";

export async function connectToMongoDB() {
  try {
    await mongoose.connect(process.env.MONGODB_URI);
    console.log("You successfully connected to MongoDB!");
    return mongoose;
    //
  } catch (err) {
    console.error("error occured when trying to connect to DB : ", err);
  }
}

// use to explicitly close connection
export async function disconnectFromMongoDB() {
  await mongoose.connection.close();
  console.log("terminated DB instance successfully");
}
