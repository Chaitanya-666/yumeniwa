// a standard apiError response is the intent for this module
// solves gap of giving exact statuscodes so the error handler knows why error occurred
// strong reason for it is also that it specifically seperates expected errors from runtime bugs
export class ApiError extends Error {
  // this doesnt exist until super has ran
  constructor(statusCode, message) {
    super(message);
    // stack and message automatically acquired thanks to super();
    this.statusCode = statusCode || 500;
  }
}
