import express from "express";
import cookieParser from "cookie-parser";
import cors from "cors";
import { router as healthRouter } from "./routes/health.route.js";
import { errorHandler } from "./middlewares/errorHandler.middleware.js";
import { notFound } from "./middlewares/notFound.middleware.js";
const app = express();

app.use(
  cors({
    origin: process.env.CORS_ORIGIN,
    credentials: true,
  }),
);

app.use(express.json({ limit: "16kb" }));
app.use(express.urlencoded({ extended: true, limit: "16kb" }));
app.use(cookieParser());

// routes after this
// also include common global middleware , eg to handle the error of 404 not found resource as no error is triggered there seperately

// import all routers here , plug routers here to app
app.use("/health", healthRouter);

app.use(notFound);
// at very last like a vaccum catch all errors
app.use(errorHandler);
// global middleware go here
// reasoning why asyncHandler from streamPulse was not carried forward here full explanation to be written by me below
export default app;
