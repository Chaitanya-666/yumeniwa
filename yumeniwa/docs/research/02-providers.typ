#import "../theme/theme.typ": *

= Research: Which Providers Can Yumeniwa Use?

#researchguide(
  written: "31 October 2026",
  sources: [Checked against each provider's official docs that evening. Items marked _not re-checked_ come from research guide 01 (23 Oct) or general knowledge; look at them again before relying on them.],
)

== Five questions to ask of every provider

+ *Write or read?* Can Yumeniwa change the user's list on the provider, or only read from it?
+ *Auth:* how does the user let Yumeniwa act for them (OAuth, a personal token, an API key)?
+ *Limits:* how many requests, how fast?
+ *Terms:* non-commercial only? Attribution? A licence on the data?
+ *Browser:* can the PWA call it directly (CORS), or must the backend relay the request? Any secret that must never ship inside the PWA?

== Anime, manga and light novels
#note[The accepted providers can track overlapping media: for example, MangaDex, MyAnimeList and AniList can all track manga.]
#table(
  columns: (auto, 1.2fr, 1.2fr, 1fr, 1.4fr, 1.4fr),
  [Provider], [Write to the list], [Auth], [Limits], [Terms and browser], [Status (Accepted/Rejected)],
  [#link("https://docs.anilist.co")[AniList]],
  [Yes: `SaveMediaListEntry` (GraphQL mutation)],
  [OAuth 2.0: authorization code or implicit grant],
  [90 requests/min; the docs currently warn the API is "in a degraded state and is limited to 30 requests per minute"],
  [Browser: allowed (CORS `*`, 23 Oct). Light novels appear as format `NOVEL` (_not re-checked_).],
  [Accepted],

  [#link("https://myanimelist.net/apiconfig/references/api/v2")[MyAnimeList] API v2],
  [Yes: "Update my anime list status", "Update my manga list status" (`PATCH`), and delete],
  [OAuth 2.0 with PKCE; "Currently, only the plain method is supported."],
  [Not stated in the docs],
  [Browser: *blocked* (preflight `405`, 23 Oct), so it needs the backend as a relay. Light novels are manga entries (_not re-checked_).],
  [Accepted],

  [#link("https://kitsu.docs.apiary.io")[Kitsu]],
  [Yes: library entries (23 Oct)],
  [OAuth 2.0 (_not re-checked_)],
  [_Not checked_],
  [API answered `200` on both `kitsu.io` and `kitsu.app` tonight. CORS unclear (23 Oct).],
  [Accepted],

  [#link("https://api.mangaupdates.com")[MangaUpdates]],
  [Yes: user lists; add or remove a series, update a list item (`/v1/lists/{id}/series`)],
  [Bearer token from logging in],
  [List writes can answer `412` "Five second update delay"],
  [Covers manga and novels. CORS unclear (23 Oct).],
  [Accepted],

  [#link("https://api.mangadex.org/docs/02-authentication/")[MangaDex]],
  [Yes: `POST /manga/{id}/status` "Update Manga reading status" (reading, on_hold, plan_to_read, dropped, re_reading, completed); chapter read markers too],
  [Only *personal clients* (password flow) exist today: "Only the account that owns a personal client can be used with it." Public clients are "not available yet".],
  [_Not checked_],
  [Usable by a single-user app with the user's own personal client; not by an app other people log in to. The API spec has no novel type: manga only.],
  [Accepted],
)

== Visual novels: VNDB is a tracker too
#note[VNDB is the de facto provider for visual novels. I believe it is robust and comprehensive enough to be one of the best providers here. *Status: Accepted.*]

VNDB is not only a read-only database. It keeps a list for each user, and since 2023-01-17 its #link("https://api.vndb.org/kana")[API] can write that list:

- `PATCH /ulist/{id}`: "Add or update a visual novel in the user's list. Requires the `listwrite` permission." There is also `DELETE /ulist/{id}`, and `PATCH /rlist/{id}` for releases.
- *Auth:* a personal token the user creates on their profile ("Applications" tab, or `https://vndb.org/u/tokens`), with the permissions `listread` and `listwrite`, sent as `Authorization: Token ...`.
- *Limits:* "up to 200 requests per 5 minutes and up to 1 second of execution time per minute"; requests longer than 3 seconds are aborted.
- *Terms:* "free for non-commercial use"; the data falls under VNDB's Data License; the API is "provided on a best-effort basis".
- *Browser:* allowed (23 Oct).

== Games: the hard case

#warn(title: "No game tracker with an official list-write API was found")[
  Every games source checked is either *metadata only* or *read-only*. None lets Yumeniwa change a user's tracking status somewhere else.
]
#note(title: "My decisions so far (games)")[
  - No game tracker was found, so the limitation of the preshipped game providers is stated explicitly: they give static information only and are not trackers. The user tracks games manually, and the provider that fetches the information prefills part of the manual entry. That is why IGDB and RAWG are accepted.
  - Even Steam only provides information here; Steam writes are not clarified. Its use: *import from the Steam library*.
  - Tracking games needs a strict definition.
]
// other providers as trackers already do have this prefill step implicitly
#table(
  columns: (auto, 1.1fr, 1.1fr, 1fr, 1.5fr, 1.5fr),
  [Source], [What it offers], [Auth], [Limits], [Terms and browser], [Status (Accepted/Rejected)],
  [#link("https://api-docs.igdb.com")[IGDB] (Twitch)],
  [Game metadata only; no user lists],
  [Twitch app Client ID + Client Secret, `client_credentials` token],
  ["4 requests per second", up to 8 open requests],
  ["free for non-commercial usage under the terms of the Twitch Developer Service Agreement". Browsers "will run into CORS errors as the API does not allow requests directly from browsers", and the secret must never ship in a PWA: backend only.],
  [Accepted],

  [#link("https://rawg.io/apidocs")[RAWG]],
  [Game metadata only],
  [API key],
  [Free plan: "up to 20,000 requests per month"],
  [Free plan: "Non-commercial projects only" and "Required backlinks to RAWG from pages where the data is used".],
  [Accepted],

  [#link("https://partner.steamgames.com/doc/webapi/IPlayerService")[Steam Web API]],
  [Read-only: owned games and playtime (`IPlayerService/GetOwnedGames`)],
  [Web API key + the user's SteamID],
  [_Not checked_],
  [Steam games only. Whether a private profile blocks it: _not re-checked_.],
  [Accepted],

  [Backloggd, HowLongToBeat],
  [No official API (23 Oct)],
  [-],
  [-],
  [Scraping them would break their terms.],
  [Rejected],
)
// gacha games come unnder live service games

=== What a game tracker actually records

For anime the progress is one number (episode 7 of 12). Game trackers record a different, richer shape:
// We have already decided we are going to differentiate this in three categories : less , medium , high volumes these buckets for game because each game needs , another idea is to let  user defined fields and such like add fields yourself except typical media stuff like , game type liveservice , gacha  , etc , since these are going to live in stores mostly due to provider limitations no need to worry
#table(
  columns: (auto, 2fr, 1.4fr),
  [What], [Example from a real tracker], [Source],
  [Status],
  [Backloggd has four toggles per game, Played, Playing, Backlog and Wishlist, which can be combined (a game can be Playing *and* Backlog). "Played" can be swapped for Completed, Abandoned, Retired or Shelved.],
  [#link("https://backloggd.com/about/")[Backloggd About], #link("https://backloggd.com/changelog/1_4_0")[changelog 1.4.0], #link("https://backloggd.medium.com/1-10-logging-update-8906f4ed3dbc")[1.10 logging update]],

  [Diary of play],
  [Backloggd's journal: a calendar where you mark the days you played. "Each log has its own journal", so one game can have several logs (playthroughs).],
  [#link("https://backloggd.medium.com/1-10-logging-update-8906f4ed3dbc")[1.10 logging update]],

  [How far],
  [HowLongToBeat's levels: Main Story, Main + Extras, Completionist (100%). The times are user-submitted and averaged.],
  [#link("https://github.com/illud/howlongtobeat")[unofficial wrapper's fields]; no official docs found],

  [Hours played],
  [Steam reports total playtime per owned game. Playnite counts the time of every game it launches, emulated ones included.],
  [#link("https://developer.valvesoftware.com/wiki/Steam_Web_API")[Valve wiki], #link("https://github.com/josefnemec/Playnite")[Playnite]],

  [Achievements],
  [Steam achievements, PlayStation trophies, Xbox achievements, RetroAchievements: a completion percentage per game.],
  [See the next table],

  [Ownership],
  [Infinite Backlog records when and where you got a game, physical or subscription, even whether it is lent out (per a 2026 roundup, _not checked on its site_).],
  [#link("https://www.achriom.com/blog/best-video-game-tracking-apps/")[Achriom roundup]],

  [Rating, review], [Common to all of them.], [-],
)

=== Where game data can be read from (none can be written to)

#table(
  columns: (auto, 1.3fr, 1.2fr, 1.4fr, 1.5fr),
  [Source], [What you can read], [Auth], [Caveats], [Status (Accepted/Rejected)],
  [Steam Web API (official)],
  [Owned games with playtime (`GetOwnedGames`); achievements per game (`GetPlayerAchievements`)],
  [Web API key + SteamID],
  [`GetOwnedGames` works only "if the profile is publicly visible" (Valve wiki). Achievements on a private profile: _untested_.],
  [Accepted],

  [#link("https://api-docs.retroachievements.org/v1/get-user-completion-progress.html")[RetroAchievements] (official)],
  [A user's completion progress for every game they played, with awards],
  [Web API key from your RA control panel; "Do not expose your API key"],
  [Retro and emulated games only. Read-only.],
  [Rejected],

  [#link("https://github.com/achievements-app/psn-api")[psn-api] (PlayStation, *unofficial*)],
  [Trophy lists, earned trophies per game, trophy summary],
  [An NPSSO token taken from a browser login, which the docs call equivalent to your password],
  [Not an official Sony API: it can break at any time, and handling a password-equivalent token is a security risk.],
  [Rejected],

  [OpenXBL (Xbox, third-party)],
  [Xbox achievements],
  [Its own API key],
  [Only a forum page calls it "free to use"; limits and terms _not confirmed_.],
  [_Undecided_],

  [Backloggd, Grouvee, Infinite Backlog, HowLongToBeat],
  [-],
  [-],
  [No official public API found. Community HowLongToBeat wrappers reverse-engineer the site and can break without notice.],
  [Rejected],
)

*Prior art worth reading:* #link("https://github.com/josefnemec/Playnite")[Playnite], an open-source (MIT) game library manager. It imports libraries from Steam, GOG, Epic and others through *plugins*, one per store, and keeps all library data locally. That is the same plugin-per-provider, local-first shape as Yumeniwa, applied to games.

#open(title: "Questions for me (games)")[
  - What is a game's *progress* in Yumeniwa: a status, hours, a completion level, an achievement percentage, a diary of sessions, or several of these?
  - Can one game have several playthroughs (Backloggd's several logs per game)? What does that do to the Record entity?
  - Since nothing can be written back, is every game record a manual record with metadata (IGDB/RAWG) and optional imports (Steam playtime, achievements) attached? Does that need a third record kind besides manual and provider?
]
#note(title: "My answers so far (games)")[
  - *Several playthroughs:* yes, one game can have several.
  - *Record shape:* manual + a bucket system, or manual + define-your-own fields, since we can't predict every game's needs. We can also ship templates in advance covering the major combinations.
  - *Buckets:* three detail levels for games: low, medium and high volume.
  - *Game types decide the detail:* online, offline, live service (gacha included), story, adventure, online FPS. Story games want dense records: a diary of sessions, walkthroughs. An online FPS like Valorant needs none of that: playtime hours, a rating, and associated material such as guides.
  - Game records will mostly live in the stores because of provider limitations.
]

== Google Drive backups (v1.1)
#note[Between v1 and v2: call it v1.1.]

*Not like a Gmail app password.* #link("https://support.google.com/accounts/answer/185833")[App passwords] let old mail apps sign in with a password over IMAP or SMTP. The Drive API accepts only OAuth 2.0 access tokens, so Drive goes through a Google Cloud project:

+ Create a Google Cloud project and enable the Drive API.
+ Configure the OAuth consent screen.
+ Create an OAuth client ID of type "Web application", listing your app's origins.
+ Request an access token with a scope, then call the API with it (#link("https://developers.google.com/identity/protocols/oauth2")[Google OAuth 2.0 overview]).

*Scopes* (#link("https://developers.google.com/workspace/drive/api/guides/api-specific-auth")[Choose Drive API scopes]):
- `drive.appdata`: a hidden folder only your app sees ("View and manage the app's own configuration data in your Google Drive"). *Non-sensitive.*
- `drive.file`: only files your app created or the user picked. *Non-sensitive.*
- `drive`: every file. *Restricted:* it needs restricted-scope verification, and "If you store restricted scope data on servers (or transmit), then you must go through a security assessment."
- Google's advice: "choose the most narrowly focused scope possible."

*Verification* (#link("https://support.google.com/cloud/answer/13463073")[Google Cloud help]): with only non-sensitive scopes, "it is not mandatory for your app to complete the app verification process." Brand verification is needed only to show an app name and logo on the consent screen.

*Two catches:*
- While the project's publishing status is "Testing" (external users), refresh tokens expire after 7 days, so the user must consent again every week. Publishing to "In production" with non-sensitive scopes avoids this.
- A browser-only PWA using Google Identity Services' #link("https://developers.google.com/identity/oauth2/web/guides/use-token-model")[token model] gets short-lived access tokens and must call `requestAccessToken()` again "from a user-driven event" (such as a button press). So no silent background backups from the browser alone; those need the authorization code model, with the backend holding a refresh token.

*How hard:* the console setup is about half an hour of forms. The OAuth flow is the same kind you already need for AniList and MyAnimeList. The real work is the choices above: which scope, and whether backups run in the background.

== The AniList outage of 21 October 2026

- *What AniList's docs say* (#link("https://docs.anilist.co/guide/considerations")[Considerations]): in severe outages AniList may lower rate limits or "temporarily suspend access to the API", announced on its Discord. A suspended API answers `403` with "The AniList API has been temporarily disabled due to severe stability issues. Please check the official AniList Discord for more information."
- *The date:* confirmed only by third-party projects that reacted to it on 2026-10-21 (for example #link("https://github.com/FACorreiaa/Aaru-AI-Media-Library/pull/86")[Aaru PR 86], #link("https://github.com/MattyMroz/AniShift/issues/64")[AniShift issue 64]). I found no dated AniList page.
- *The PHP flaw is real:* "PHP2Shell", CVE-2026-109618 and CVE-2026-109619, unauthenticated remote code execution in PHP core. PHP shipped emergency fixes on 21 October (8.2.35, 8.3.36, 8.4.27, 8.5.12); attacks began on 17 October; CISA added both to its Known Exploited Vulnerabilities catalog (#link("https://isc.sans.edu/diary.html?storyid=40312")[SANS ISC], #link("https://www.bleepingcomputer.com/news/security/cisa-confirms-php2shell-vulnerabilities-now-exploited-in-attacks/")[BleepingComputer]).
- *The link between the two is not sourced.* No source found says AniList's shutdown was caused by PHP2Shell; only the dates match. To keep that claim in the wiki, find AniList's Discord announcement. Otherwise state the two facts separately, without the cause.

== What must go through the backend

From the facts above:
- *Blocked in the browser:* MyAnimeList (CORS) and IGDB (CORS, and a secret).
- *Background Drive backups:* need a refresh token held by the backend.
- *Callable from the browser:* AniList and VNDB.
- *Unclear:* Kitsu and MangaUpdates (test with a real request).

#open(title: "Questions for me to decide")[
  - Games: if no tracker can be written to, is Yumeniwa itself the tracker for games, with IGDB or RAWG for metadata and Steam for playtime imports? Or do games leave v1? _Decision pending._
  - Drive (decided 31 Oct: after v1, before v2): which scope? Is a "Back up now" button enough, or are background backups needed (which means the backend)? *My answer:* a defined scope; background backup services when the stores comply, queued automatically.
  - MyAnimeList and IGDB need the backend as a relay. What does that do to offline-first and to "no single point of failure"?
  - The non-commercial terms (VNDB, IGDB, RAWG): does that matter for how you publish Yumeniwa? *My answer:* Yumeniwa is non-commercial, so no concern.
]
