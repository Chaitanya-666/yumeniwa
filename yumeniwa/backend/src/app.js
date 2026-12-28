// all packages here
import express from "express";
import cookieParser from "cookie-parser";
import cors from "cors";

// also include common global middleware , eg to handle the error of 404 not found resource as no error is triggered there seperately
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
// import just master router ( with exception of health router ), in master router everything else exists
import { masterRouter } from "./routes/masterRouter.route.js";
import { healthRouter } from "./routes/health.route.js";
// route wiring goes here
app.use("/api/v1", masterRouter);
app.use("/health", healthRouter);
// prevent from getting express html error page , get a json instead
app.use(notFound);
// at very last like a vaccum catch all errors
app.use(errorHandler);
// global middleware go here
// reasoning why asyncHandler from streamPulse was not carried forward here full explanation to be written by me below
export default app;
