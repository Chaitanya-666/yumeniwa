import { ApiError } from "../utils/apiError.js";

export const queryAnimeByName = async (name) => {
  let query = `
  query ($id: Int, $page : Int, $perPage: Int , $search : String!){
    Page (page: $page, perPage : $perPage){
      pageInfo{
        currentPage
        hasNextPage
        perPage
      }  
      media (id: $id, search : $search , type : ANIME){
        id
        title{
          romaji
      }
    }
  }  
}
`;
  // Define our query variables and values that will be used in the query request
  let variables = {
    search: name,
    page: 1,
    perPage: 50,
    // need to specify I Ideally want unlimited response per page
  };

  // Define the config we'll need for our Api request
  let url = "https://graphql.anilist.co",
    options = {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
      },
      body: JSON.stringify({
        query: query,
        variables: variables,
      }),
    };
  let reply;
  try {
    reply = await fetch(url, options);
    // need to handle sensitive anilist retry after ideally with something like exponential backoff , but then again it needs to be enforced by quite some other services too need a middleware here ?
  } catch (err) {
    console.error("When Searching by anime name following occured", err);
    throw new ApiError(502, "Could not reach AniList please try again");
  }
  if (reply.ok) {
    //TODO: header arrived now need to wait for rest of the body to come , json it aswell ( its in a form of promise so be careful)
    // handle body carefully from reply
    const data = await reply.json();
    //console.log(data.data.Page.media);
    return data;
  } else {
    // for a failed reply
    console.log("Failed reply of : ", await reply.json());
    throw new ApiError(502, "Bad reply from anilist");
  }
};
