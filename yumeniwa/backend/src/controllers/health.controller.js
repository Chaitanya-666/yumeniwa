import { smokeTest } from "../services/health.service.js";
export function handleSmoke(req, res) {
  try {
    smokeTest(req);
    res.status(200).json({
      message: "successfully ran smoke test",
    });
  } catch (error) {
    console.error("error occured when smoke testing", error);
  }
}
