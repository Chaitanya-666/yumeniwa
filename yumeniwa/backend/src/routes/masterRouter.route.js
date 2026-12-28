import { Router } from "express";
import { animeRouter } from "./anime.route.js";
const masterRouter = Router();
masterRouter.use("/anime", animeRouter);
export { masterRouter };
