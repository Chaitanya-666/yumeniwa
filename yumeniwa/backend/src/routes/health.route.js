// in routes/ route.js simply create corresponding router , import controller methods , keep on plugging subroutes with functions from controller
import { Router } from "express";
import { handleSmoke } from "../controllers/health.controller.js";
const healthRouter = Router();
healthRouter.get("/smoke", handleSmoke);
export { healthRouter };
