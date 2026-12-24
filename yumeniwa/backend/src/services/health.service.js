export function smokeTest(req) {
  console.log(
    "Smoke test ran for req successfully",
    req.method,
    " ",
    req.originalUrl,
  );
}
