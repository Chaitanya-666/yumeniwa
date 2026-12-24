import express from "express";
import { router as healthRouter } from "./routes/health.route.js";
const app = express();
// also include common global middleware , eg to handle the error of 404 not found resource as no error is triggered there seperately

// import all routers here , plug routers here to app
app.use("/health", healthRouter);

// global middleware go here
// reasoning why asyncHandler from streamPulse was not carried forward here full explanation to be written by me below
export default app;
