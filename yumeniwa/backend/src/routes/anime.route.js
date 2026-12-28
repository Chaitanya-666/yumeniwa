import { Router } from "express";
import { handleAnimeSearchByName } from "../controllers/anime.controller.js";
const animeRouter = Router();
animeRouter.get("/search", handleAnimeSearchByName);
export { animeRouter };
