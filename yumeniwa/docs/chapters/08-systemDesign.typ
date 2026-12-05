#import "../theme/theme.typ": *
// Skeleton: headings and "To fill" prompts written by Claude on 4 Dec 2026, on my request
// (format explained in research guide 03). Every word of content is mine. Delete each #tofill box once its section is filled.
= System design log :
#note[This is essentially my log as i kept working on the project . All decisions , tradeoffs I observed as I worked on , this essentially explicitly tracks this entire project's life ]
== Scope of v1
/*
#tofill(
  done: [every must-have in Ch 2 is marked _v1 (by 30 Dec)_ or _v1.1_, and "shipped" is defined in one line each: what is deployed, where, what a stranger can do on day one, what I show the reviewer.],
)[
  What is in v1 and what moves to v1.1, with one reason per cut. Then the definition of "shipped".
]
*/
== Goals and non-goals
=== Goals
#note[TBD]
=== non-Goals
Explicitly defining non-goals the things andor functionalities yumeniwa doesnt provide
== Constraints
#tofill(
  done: [each constraint has a source (a decision, a deadline, a provider's terms) and none of them is really a design choice in disguise.],
)[
  What is fixed and not up for choice. Think about: time (hours to 30 Dec), people (solo, no AI code), technology already decided, money (hosting budget), legal (provider terms, from research guide 02), the platforms it must run on.
]

== System context (C4 level 1)
#tofill(
  done: [one diagram with a legend, plus a table: every person and outside system, and what crosses the boundary in each direction.],
)[
  Yumeniwa as one box. Around it: who uses it, and which outside systems it talks to. Nothing inside the box yet.
]
// #diagram("c4-context.drawio.svg", caption: [System context])

== Solution strategy
#tofill(done: [half a page at most; every idea points to the ADR that records it.])[
  The 3–5 key ideas the whole design rests on, one paragraph each: the idea, and which goal or quality need it serves.
]

== Containers (C4 level 2)
#tofill(
  done: [a diagram with a legend; for every container: responsibility, technology, the data it owns, and how it talks to the others (protocol, sync or async).],
)[
  The separately running pieces (apps, services, data stores) inside the Yumeniwa box, and the arrows between them.
]
// #diagram("c4-containers.drawio.svg", caption: [Containers])

=== Data model → Ch 3
#tofill(
  done: [Ch 3 lists every collection with fields, types, indexes and an example document, and says which store owns each piece of data.],
)[]

=== Interfaces → Ch 5
#tofill(
  done: [Ch 5 lists every route with method, auth, request and response shape, and error cases; plus one error format used everywhere.],
)[]

=== Runtime flows → Ch 4
#tofill(
  done: [each v1 flow in Ch 4 has a sequence diagram, and at least one failure path (network gone, provider error, conflict) is drawn per flow.],
)[]

== Components (C4 level 3)
#tofill(
  done: [a component diagram for each container that holds real logic; each component has one stated responsibility.],
)[
  Zoom into the containers with the most logic. Which parts live inside them, and who calls whom?
]

== Deployment
#tofill(
  done: [a diagram or table: every container → where it runs, how code gets there, how config and secrets reach it, how data is backed up.],
)[
  Environments (local, production), hosting for each container, domain and HTTPS, environment variables, the deploy steps, and the rollback plan if a deploy breaks.
]

== Cross-cutting concepts
#tofill(
  done: [each concept below has a decision (or "not in v1" with a reason), written once and referred to from everywhere else.],
)[
  Decisions that apply across the whole system rather than to one box.
]
=== Authentication and sessions
#tofill[]
=== Validation and error handling
#tofill[]
=== Logging and observability
#tofill[]
=== Configuration and secrets
#tofill[]
=== Provider calls: limits, retries, relaying
#tofill[]
=== Offline behaviour, sync and conflicts
#tofill[]
=== Security (OWASP topics that apply)
#tofill[]

=== Quality scenarios → Ch 6
#tofill(
  done: [every quality need in Ch 6 is written as a scenario: _source, stimulus, artifact, environment, response, response measure_ (arc42 §10). If it has no measure, it can't be tested.],
)[]

== Decision log (ADRs)
#tofill(
  done: [one ADR per significant decision, numbered, never rewritten after acceptance (a new ADR supersedes an old one).],
)[
  Nygard's template, one per decision:
  - *ADR-NNN: Title*
  - *Status:* proposed / accepted / superseded by ADR-MMM
  - *Context:* the forces at play
  - *Decision:* what I chose
  - *Consequences:* what gets easier, what gets harder, what I rejected and why
]

// ADR skeletons added by Claude on 5 Dec 2026, on my request. Only the "Decision" line is filled: it restates
// a decision I already made (date and source given). Context, consequences and rejected options are mine to write.
#note(
  title: [Status words],
)[_Proposed_: written down, not settled. _Accepted_: settled; never edited again. _Superseded by ADR-NNN_: replaced by a newer record.]

=== ADR-001: v1 providers: AniList, VNDB, Steam Web API
*Status:* Accepted, 5 Dec 2026. Supersedes the provider draft of 31 Oct (project doc, decision log). \
*Decision:* one provider per kind of media. AniList for anime, manga and light novels (LN as `MANGA` + format `NOVEL`); VNDB for visual novels; Steam Web API for games, read-only. Dropped: MyAnimeList, Kitsu, MangaDex, MangaUpdates.
#tofill(done: [each dropped provider has a one-line reason, and every gap this creates is listed.])[
  *Context:* what did I need from a provider, and which facts in research guide 02 ruled each one in or out (write access, auth, CORS, terms, personal-client rules)? \
  *Consequences:* which users and media does this leave out? What happens when AniList is slow or down (its limit drops to 30 requests a minute when degraded)? \
  *Rejected:* MyAnimeList, Kitsu, MangaDex, MangaUpdates, RetroAchievements: why each.
]

=== ADR-002: MERN stack with JavaScript; MongoDB through Mongoose
*Status:* Accepted, 19 Oct 2026. \
*Decision:* MongoDB, Express, React and Node, in JavaScript; MongoDB accessed through Mongoose.
#tofill(
  done: [the why and the rejected options from the project doc's decision log are here in my own words, plus when I will re-check MongoDB against PostgreSQL.],
)[
  *Context / why:* already in the project doc's decision log (19 Oct): move it here. \
  *Consequences:* what does choosing MongoDB cost once the ER model exists (KnoTex 7.7: shape, rules, access)? \
  *Rejected:* PERN, TypeScript, Next.js, the native MongoDB driver.
]

=== ADR-003: Ship to PC and Android as a PWA
*Status:* Accepted, 19 Oct 2026. \
*Decision:* one React codebase, installed as a progressive web app on desktop and Android.
#tofill(done: [the browser limits that affect an offline app are named, with what I do about each.])[
  *Consequences:* which browser limits matter for an offline-first PWA (KnoTex Web.8: storage eviction, Safari's seven-day rule, Background Sync support)? \
  *Rejected:* React Native + Expo, Capacitor, Electron / Tauri (already listed in the decision log; add the why).
]

=== ADR-004: The central store is the source of truth
*Status:* Accepted, 23 Oct 2026; restated 5 Dec 2026 ("the central store is always the source of truth"). \
*Decision:* pull from providers → I confirm → the central store becomes the truth → changes are pushed to the other providers and to my clients.
#tofill(
  done: [it says exactly what the central store may refuse, and what happens when a provider changes behind its back.],
)[
  *Context:* why one authority instead of every device being equal (as in git)? \
  *Consequences:* what does the central store refuse, and what does a client do then? If I edit an entry on AniList's website directly, which side wins, and how does Yumeniwa find out? \
  *Rejected:* "latest provider entry wins automatically" (decision log, 23 Oct): why. \
  *Check against ADR-014:* the 23 Oct wording says changes go "to the other providers". Does that still hold now that provider-to-provider sync is a non-goal and each media type has one provider?
]

=== ADR-005: Offline-first, with a client store and an outbox
*Status:* Accepted, 23 Oct 2026 (offline-first); outbox as its own entity, 5 Dec 2026. \
*Decision:* each client keeps its own store and works without a network; changes made offline wait in an outbox and are pushed when the network returns.
#tofill(done: [the flush is described step by step, including a lost reply and a retry.])[
  *Context:* why offline-first (the AniList outage of 21 Oct; my own use)? \
  *Current idea (6 Dec):* whenever a client boots, it asks the central store first and compares. What if it boots offline? What exactly is compared: every record, or something smaller first? \
  *Current idea for D8 (6 Dec):* before sending, ask the other side what it does not have yet, as git's fetch does. Does that also make a retry harmless when the server applied a push but the reply was lost? \
  *Consequences:* a flush can be sent twice: how is the second copy recognised (D8, still open)? What does the 30 Dec review show of this, if the review is backend only? \
  *Rejected:* server-first design (decision log, 23 Oct).
]

=== ADR-006: Git-style versioning per record
*Status:* Proposed. Open: version numbers or hashes, and what the merge base is after many syncs (D6). \
*Decision so far (Ch 2, 5 Dec):* a record is the unit of versioning; record fields are the merge unit; each record keeps a base-version snapshot; an outbox push batch plays the role of a commit. \
*Current thinking (6 Dec):* every store (each client and the central store) is a full copy, as in git. Store snapshots, not diffs. Identity by hashes; order possibly by store timestamps (still thinking). Keep the last three versions in rotation: the oldest of the three is a complete snapshot, the two newer ones are quick changes over it. Open: do clients, or even the central store, need full history at all? The first merge base is v0 (ADR-015).
#tofill(done: [D6 is answered in my own words, and this ADR is either accepted or superseded.])[
  Answer the questions in research guide 04, "Where git stops", before accepting this. \
  If a phone stays offline for five versions, is its merge base still inside the three-version window? If not, what happens? \
  Order by timestamps: whose clock (KnoTex Ch 12, "Detecting Concurrent Writes")? \
  *Rejected:* last-write-wins; whole-store versioning (like a git commit of everything).
]

=== ADR-007: Conflicts are resolved by me, by hand
*Status:* Accepted, 31 Oct 2026; restated 5 Dec 2026. Open: the precise definition of a conflict (D7). \
*Decision:* when a conflict happens, the user resolves it manually. Providers never see a conflict: Yumeniwa resolves it before anything reaches a provider. \
*Definition so far (6 Dec):* a conflict is when a client store's snapshot and the central store's snapshot disagree about a record. If one store's snapshot contains the other's, it is a fast-forward, not a conflict (the phone saw Monster ep 1, the PC saw ep 2: ep 2 already contains ep 1). Still to work through with cases and flows. Open: is a conflict detected and resolved on the backend or on the client?
#tofill(done: [a conflict is defined precisely, and the definition agrees with ADR-006's merge unit.])[
  *Context:* is a client that is merely behind (older version, no edits of its own) in conflict? Are two edits to *different* fields of one record a conflict, given that fields are the merge unit? \
  What does "contains" mean for a field that does not only grow, such as status (watching → dropped) or a rating? \
  *Rejected:* latest platform wins and the user is told (ideas log, superseded 31 Oct).
]

=== ADR-008: One role: the user
*Status:* Accepted, 23 Oct 2026. \
*Decision:* no role-based access; the app exists for its one user.
#tofill[*Consequences:* what does this remove from auth and the data model? What would adding a second role later cost?]

=== ADR-009: Five media types, built one at a time
*Status:* Accepted, 23 Oct 2026 (types); 5 Dec 2026 (order). \
*Decision:* v1 tracks anime, manga, light novels, visual novels and games; web novels are nice-to-have. Built in the order anime → manga → light novels → visual novels → games, with anime in full depth first.
#tofill[*Context:* why this order? *Consequences:* what in the data model must be general from day one so that manga does not force a rewrite of anime?]

=== ADR-010: Games are tracked manually, with a Steam hook
*Status:* Accepted, 5 Dec 2026 (Ch 2). \
*Decision:* a game record is mostly manual (status, play diary, hours, achievements); when I make an entry, a hook fills the basics from the Steam Web API.
#tofill[*Context:* no game tracker with a list-write API exists (research guide 02). *Consequences:* what happens when the hook runs offline, or Steam fails? What about games not on Steam?]

=== ADR-011: Google Drive backups come after v1
*Status:* Accepted, 31 Oct 2026. \
*Decision:* Drive backups ship after v1 and before v2.
#tofill[*Why:* still "to fill" in the decision log (research guide 02: Google Cloud OAuth setup, 7-day refresh tokens in Testing mode). *Rejected:* Drive in v1; Drive only in v2 or later.]

=== ADR-012: What the 30 December review shows
*Status:* Accepted, 5 Dec 2026. \
*Decision:* 30 Dec is a review checkpoint, not a release. It shows the backend only: a few routes, built in full depth for one slice (anime), demonstrated with Postman against a live database.
#tofill(done: [exit criteria are written as demos I can break on purpose.])[
  *Context:* the reviewer's ask (understanding over breadth); the hours available. \
  *Consequences:* what does the reviewer *not* see (client store, outbox, providers?), and how do I say so up front (non-goals, D2)?
]

=== ADR-013: Process: V-model for fixed parts, iterative for the rest
*Status:* Accepted, 1 Nov 2026; detail added 5 Dec 2026. \
*Decision:* the V-model for parts that are fixed and precisely defined, iteration for parts that change. Test cases are written as soon as each spec is finished; requirements and acceptance testing are skipped because I am the stakeholder.
#tofill[*Consequences:* which test levels remain, which tool runs each, and when are they written? (§ Test plan by level)]

=== ADR-014: No provider-to-provider sync (a non-goal)
*Status:* Accepted, 6 Dec 2026. \
*Decision:* Yumeniwa syncs between a provider and the central store only. "Cross sync" is out: if Monster came in from AniList, Yumeniwa does not make it appear on another provider (such as MyAnimeList) by itself.
#tofill(done: [it is listed under Non-goals, and ADR-004 is checked against it.])[
  *Context:* why is this out of scope (and is it out for v1 only, or for good)? \
  *Consequences:* what will a user who uses two trackers for the same media expect, and what do I tell them?
]

=== ADR-015: Initial import first; it builds v0, the first merge base
*Status:* Accepted, 6 Dec 2026. \
*Decision:* the first import from all connected providers runs first and builds every store. Manual entries are allowed only after it finishes, so nothing changes while the stores are being built. That state is version v0, the first merge base. (The glossary's base-version snapshot was v1; now v0.)
#tofill(done: [a second device joining later, and a later re-import, are both covered.])[
  *Consequences:* a phone joins a week later: what is *its* base? A provider changes after v0 (I edit AniList on its website): is that a new import, or a sync? What does the user see while the import runs, and what if it fails halfway?
]

== Risks and technical debt
#tofill(
  done: [a table: risk, likelihood, impact, what I do about it. Plus every shortcut I take on purpose, so it isn't forgotten.],
)[]

== Test plan by level
#tofill(
  done: [for each design level above, the test level that checks it, what tool runs it, and *when* those tests get written.],
)[
  Use my V-model notes from Software Testing. Which test level pairs with the scope and goals, which with the containers and interfaces, which with the components? Are those tests written on the way down the V or on the way up?
]

== Build plan to 30 December
#tofill(
  done: [the five phases (design → iterative tests → backend → frontend → deploy) with hours each, adding up to the real budget, and one demonstrable milestone per week.],
)[]
