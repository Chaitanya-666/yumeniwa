import { queryAnimeByName } from "../services/searchAnimeByName.service.js";
import { ApiError } from "../utils/apiError.js";
import { ApiResponse } from "../utils/apiResponse.js";
export const handleAnimeSearchByName = async (req, res) => {
  // simply inspect req.query.name , need to check exactly that  matches
  if (!req.query.name) {
    // wrong input need proper name , need further rules that input atleast 4 or 5 letters or smallest romaji , that rule is controller's toJSON();
    // TODO : Pagination via hasNextPage , further fine grained control like filters and what not
    throw new ApiError(400, "Please enter valid anime name");
  } else {
    const anime = await queryAnimeByName(req.query.name);
    const reply = new ApiResponse(200, anime, "Successful search");
    res.status(reply.statusCode).json({
      data: reply.data,
      message: reply.message,
    });
  }
};
