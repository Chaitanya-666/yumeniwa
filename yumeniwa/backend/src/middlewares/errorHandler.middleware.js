// job is to inform client about the error and status codes , plain js error handler gave no statuscode our custom apierror handled it , now we recieve a standard shape we further  use a centralized error  handler to further handle it
// also express builtin error handler returns html page rather than json error
// not only report back to the client but also log errors for the developer
import { ApiError } from "../utils/apiError.js";
const errorHandler = (err, _req, res, _next) => {
  const statusCode = err.statusCode;
  const errorMessage = err.message;
  console.error("Following error occured at runtime : ", err);
  // log it for the developer
  // decide whether error was expected or not
  if (err instanceof ApiError) {
    res.status(statusCode).json({
      message: errorMessage,
    });
  } else if (statusCode >= 400 && statusCode < 500) {
    // TODO: give expressive message for crucical typical errors like 400 bad json , 413 large payload
    res.status(statusCode).json({
      message: err.type || "unknown reason but malformed request",
    });
  } else {
    res.status(500).json({
      message: "Something Went Wrong",
    });
  }
};
export { errorHandler };
