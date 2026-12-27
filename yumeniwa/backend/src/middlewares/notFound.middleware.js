import { ApiError } from "../utils/apiError.js";

// express typical 404 reply is with a html page we want to give back json instead
export const notFound = (req) => {
  throw new ApiError(
    404,
    `Requested route does not exist : ${req.originalUrl}`,
  );
};
