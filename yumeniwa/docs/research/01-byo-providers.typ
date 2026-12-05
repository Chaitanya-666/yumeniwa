#import "../theme/theme.typ": *

= Research: How Hard Is "Bring Your Own Provider"?

#researchguide(
  written: "23 October 2026",
  sources: [Provider behaviour was checked with live requests from this laptop that day.],
)

== What BYO can mean: three levels

"Bring your own provider" is not one feature. It is a ladder, and each rung costs much more than the one below it.

#table(
  columns: (auto, 1.4fr, 1.6fr),
  [Level], [What the user brings], [What Yumeniwa must already contain],
  [1 · Configure],
  [Credentials or a base URL for a provider *type* Yumeniwa already knows (their own AniList account, a self-hosted instance)],
  [One adapter per provider type, written by you],

  [2 · Describe],
  [A file (JSON or similar) that describes an unknown API: endpoints, auth style, how its fields map onto Yumeniwa's fields],
  [A generic engine that reads such files and a format (a "contract") that can express every API you want to support],

  [3 · Code],
  [A plugin: real code that talks to the provider],
  [A plugin API, a loader, and a sandbox, because the code is untrusted],
)

== The six hard parts

=== 1. Every provider authenticates differently
AniList and MyAnimeList use OAuth 2.0; VNDB uses a personal API token with permissions (`listread`, `listwrite`) #link("https://api.vndb.org/kana")[(VNDB docs)]; others use API keys or nothing. A level-2 file must be able to describe all of these, including how tokens refresh.

=== 2. Browsers block some providers (CORS)
An offline-first PWA wants to call providers from the browser. Whether it can depends on each provider's CORS headers. Preflight requests sent from origin `http://localhost:5173` on 23 Oct:

#table(
  columns: (auto, 1fr),
  [Provider], [Result],
  [AniList], [Allowed: `Access-Control-Allow-Origin: *`],
  [VNDB], [Allowed: echoes the requesting origin, allows `Authorization`],
  [MyAnimeList API], [*Blocked*: preflight answered `405`, no CORS headers],
  [Kitsu, MangaUpdates], [Unclear: the preflight got `403`; test again with a real request],
)

A provider that blocks browsers can only be reached through a server that forwards the request (a relay). So BYO decides part of what your Express backend is for.

=== 3. A relay that calls user-supplied URLs is a security hole
If users can make your server call *any* URL, an attacker can point it at internal addresses. This attack is *server-side request forgery* (SSRF); read the #link("https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html")[OWASP SSRF prevention cheat sheet] and KnoTex Ch 19 (SSRF).

=== 4. Running someone else's code needs a real sandbox
Node's documentation states plainly: "The `node:vm` module is not a security mechanism" #link("https://nodejs.org/api/vm.html")[(Node docs)]. In the browser, isolation comes from Web Workers and sandboxed iframes (#link("https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/iframe")[MDN: iframe `sandbox`]). Level 3 is a security project of its own.

On a Linux server, isolation can also come from the operating system rather than the language: *seccomp* lets a process declare which system calls it may make, and the kernel kills it on any other. Cloudflare shows how to apply it without changing the program, through systemd's `SystemCallFilter=` or a preloaded library, and argues for allowlists over denylists and for killing the process over returning an error (#link("https://blog.cloudflare.com/sandboxing-in-linux-with-zero-lines-of-code/")[Korchagin, "Sandboxing in Linux with zero lines of code", Cloudflare, 2020]). It limits what a compromised plugin can do; it does not stop a plugin from misusing the network calls you allow it.

=== 5. Providers disagree on meaning, not just format
Status sets differ (AniList has `REPEATING` and `PAUSED`; MyAnimeList has `on_hold`; VNDB uses labels), and score scales differ. A contract has to say what happens to a value that has no equivalent on the other side: this is *lossy mapping*. Concepts to read: *canonical data model* and the #link("https://learn.microsoft.com/en-us/azure/architecture/patterns/anti-corruption-layer")[anti-corruption layer pattern].

=== 6. Limits and maintenance
Each provider has its own rate limit (AniList 90 requests per minute, temporarily 30; VNDB 200 requests per 5 minutes), pagination and error format. And when a provider changes its API, every adapter or description file for it breaks: someone has to maintain them.

== How others did it

#table(
  columns: (auto, 1fr),
  [Project], [Approach],
  [#link("https://mihon.app/docs/guides/tracking")[Mihon] trackers],
  [Six trackers built into the app (level 1); sync is one-way, app to tracker, and queued while offline],

  [#link("https://mihon.app/docs/faq/browse/extensions")[Mihon] extensions],
  [Level 3 for *content sources*: installable code packages from separate repositories, with trust warnings to the user],

  [#link("https://developers.home-assistant.io/docs/creating_integration_manifest")[Home Assistant] integrations],
  [Level 3 with a strict contract: every integration ships a manifest, and a published #link("https://developers.home-assistant.io/docs/core/integration-quality-scale/")[quality scale] grades them],

  [#link("https://github.com/FuzzyGrim/Yamtrack")[Yamtrack], #link("https://github.com/IgnisDa/ryot")[Ryot]],
  [No BYO: a fixed set of providers plus imports],
)

== Feasibility at a glance

- *Level 1* is ordinary adapter work: one module per provider behind one interface. Feasible from day one.
- *Level 2* needs a contract expressive enough for auth, pagination, rate limits and field mapping. Feasible, but designing that format well is a project on its own; study how others describe APIs (for example the OpenAPI specification) before inventing one.
- *Level 3* adds sandboxing and SSRF defences. High risk for a first version.

#open(title: "Questions for me to decide")[
  Which level does v1 need? Which providers ship built in? Can a provider that blocks CORS still work offline-first, and what does the relay mean for the "no single point of failure" goal?
]
