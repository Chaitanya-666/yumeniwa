import express from "express";
let app = express();
// also include common global middleware , eg to handle the error of 404 not found resource as no error is triggered there seperately

// import all routes here

// global middleware go here
app.listen(process.env.APP_PORT);
export { app };
