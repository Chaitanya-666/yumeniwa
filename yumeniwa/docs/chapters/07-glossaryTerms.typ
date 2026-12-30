#import "../theme/theme.typ": *
= Glossary

== Domain terms

/ Provider: A third-party service that holds media data and, usually, users' lists, such as AniList, MyAnimeList or VNDB. Yumeniwa reads from it and, where its API allows, writes back. The code that talks to a provider is an *adapter* (see Technical terms).
/ BYO: Bring your own provider: the user connects a provider that Yumeniwa does not ship with.
/ Client: A running instance of Yumeniwa on one of the user's devices: the PWA on a phone or the web app on a PC. Each client has its own client store.
/ Store: A database that holds a user's records. It has two specialisations:
  - *Client store:* the store kept on a client's device, so that client keeps working offline.
  - *Central store:* the single store treated as the source of truth; client stores sync with it. In the current draft, syncing with providers also passes through it.
/ Record: The known facts about one title (name, description, type, provider), shared by all users. (Changed 30 Dec: it used to mean the user's own tracked entry, which is now the userEntry. See Chapter 3.) By origin it is one of two specialisations:
  - *Manual record:* created by the user without any provider. It syncs between stores but never with a provider.
  - *Provider record:* originated from a provider. It syncs between stores and, where that provider's API allows writes, with the provider.
/ Sync: The process that brings stores to the same state: the central store's version of each record is treated as true, and client stores are updated to match it.
/ Conflict: A state during sync in which two or more stores hold different versions of the same record. It is resolved by confirming which version is true, by comparing the central and client versions.
// Entries below written down by Claude on 5 Dec 2026 from my own answers that day, on my request; the meaning is mine.
// The next two and the Record change written down by Claude on 30 Dec 2026 from my decisions that day, on my request.
/ userEntry: What one title means to one user: status, score, notes and dates. It belongs to exactly one user, points to one record, and must exist in at least one store.
/ Synced (clientSynced): A client's private note of the last state it and the central store agreed on. Comparing each side with it shows which side changed. It is never shared between clients.
/ Remote: In Yumeniwa's Git analogy, the central store: each client syncs with it, as a local repository does with its remote.
/ Fast-forward (Yumeniwa): When a record changed on one side only, the change is applied to the other side automatically, without treating it as a conflict.
/ Aggregation: Yumeniwa collecting the user's records from a fixed set of providers into its own stores, like a funnel.
/ Hook: A function that runs automatically when the user makes a manual entry. Once the fields its record type needs (such as name and type) are filled in, the hook fetches information about the item and shows it; the user can then edit it.
/ Outbox: A queue on the client that faces outwards, towards the central store. It holds the changes waiting to be committed while the network is lost or too slow.
/ Push batch: Everything the outbox gathered between losing the network (or sitting idle) and reconnecting. When the connection is back at a reasonable speed, the batch is flushed to the central store.
/ Base-version snapshot: The first version (v0) of every store. The initial import from all providers runs first and builds every store; no manual entry is allowed until it finishes. That state is v0, the first merge base. (Changed 6 Dec from v1.)

#open(title: "Still to settle")[
  - *Aggregator:* Ch 1 uses "aggregation" for what Yumeniwa does, but the Ch 4 draft calls the providers "aggregators". Pick one meaning.
  - Base-version snapshot: after many syncs, is the merge base still v1, or the last version both sides agreed on? And are version numbers enough, or are hashes needed?
  - Does the central store sync with providers, or does each client? The Store entry and my stated architecture (clients talk to providers) disagree.
  - Sync: is the central version *always* true, or only usually?
  - Conflict: if a client's version is newer and the other side has not changed since the last sync, is that a conflict or just an update? (See *three-way merge*.)
]

== Technical terms

#note[Technical terms below were written with research assistance from Claude; key definitions link to their source. Domain terms (above) are my own.]
// Technical terms updated 5 Dec 2026 (Claude): terms from the updated Ch 2–3, Ch 8 and research guides 02–03.

=== Web and APIs
/ API: An interface through which one program requests data or actions from another, such as AniList's interface for reading and updating lists.
/ Endpoint: One address an API exposes, identified by a URL and an HTTP method.
/ HTTP: The request–response protocol of the web: a client sends a request (method, URL, headers, body) and a server returns a response with a status code (#link("https://developer.mozilla.org/en-US/docs/Web/HTTP")[MDN]).
/ REST: An architectural style for HTTP APIs in which resources have URLs and are read or changed with standard methods (GET, POST, PUT, PATCH, DELETE), and each request carries everything the server needs.
/ GraphQL: A query language for APIs in which the client names exactly the fields it wants, usually through a single endpoint; AniList's API uses it (#link("https://graphql.org/learn/")[graphql.org]).
/ JSON: A text format for structured data built from objects, arrays, strings, numbers, booleans and null (RFC 8259).
/ CRUD: Create, read, update, delete: the four basic operations on stored records.
/ Pagination: Splitting a large result into pages or chunks fetched one request at a time; AniList returns a user's list in chunks of up to 500 entries.
/ Rate limit: The maximum number of requests a client may send to an API in a time window; going over it usually returns HTTP 429 Too Many Requests.
/ Origin: The scheme, host and port of a URL; `http://localhost:5173` and `http://localhost:8080` are different origins.
/ CORS: Cross-Origin Resource Sharing: response headers with which a server allows pages from other origins to read its responses; the browser enforces it (#link("https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS")[MDN]).
/ Preflight request: An `OPTIONS` request the browser sends before some cross-origin requests (for example, ones carrying an `Authorization` header) to ask the server whether the real request is allowed. If the answer lacks the right CORS headers, the real request is never sent.
/ Status code: The three-digit number in an HTTP response that says how the request went: 2xx success, 3xx redirect, 4xx client error (403 Forbidden, 405 Method Not Allowed, 412 Precondition Failed, 429 Too Many Requests), 5xx server error (#link("https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status")[MDN]).
/ Relay (backend relay): A server route that calls a third-party API on the client's behalf and passes the answer back. Used when the browser may not call that API directly (CORS), or when a secret must stay on the server. It is a kind of proxy.
/ Metadata: Data that describes an item rather than the user's progress on it: title, cover image, episode or chapter count, release date, genres.
/ ETag and If-Match: An ETag is a version tag a server sends with a resource. A client that sends it back in an `If-Match` header asks the server to apply the update only if the resource is still at that version; if not, the server answers 412 Precondition Failed (#link("https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers/If-Match")[MDN]).

=== Authentication and security
/ OAuth 2.0: A framework that lets a user grant an application limited access to their account on another service without sharing their password (RFC 6749).
/ PKCE: Proof Key for Code Exchange, an OAuth extension that stops a stolen authorisation code from being used; required for apps that cannot keep a secret, such as browser and mobile apps (RFC 7636).
/ Access token: A short-lived credential sent with each request to prove what the caller may access.
/ Refresh token: A longer-lived credential used only to obtain new access tokens when they expire.
/ Bearer token: An access token sent in the header `Authorization: Bearer <token>`. Whoever holds ("bears") it can use it, so it must be kept secret (RFC 6750).
/ API key: A fixed secret string that identifies the calling application to an API. Unlike an OAuth token, it is not tied to one user's permission grant.
/ Authorization code grant: The OAuth 2.0 flow in which the user signs in at the provider, the provider redirects back to the app with a short-lived code, and the app exchanges that code for tokens (RFC 6749 §4.1).
/ Implicit grant: An older OAuth 2.0 flow that returned the access token directly in the redirect URL. The current OAuth security best practice says clients "SHOULD NOT use the implicit grant" (#link("https://www.rfc-editor.org/rfc/rfc9700")[RFC 9700], 2025); use the authorization code grant with PKCE instead.
/ JWT: JSON Web Token, a compact, signed token that carries claims (such as a user id and an expiry time) the server can verify without a database lookup (RFC 7519).
/ SSRF: Server-side request forgery: tricking a server into sending requests to addresses the attacker chooses, often internal ones (#link("https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html")[OWASP]).
/ Sandbox: An isolated environment that limits what running code can access, used to run code that is not trusted.
/ seccomp: A Linux kernel feature that restricts which system calls a process may make (#link("https://blog.cloudflare.com/sandboxing-in-linux-with-zero-lines-of-code/")[Cloudflare]).

=== Clients and offline work
/ PWA: Progressive web app: "an app that's built using web platform technologies, but that provides a user experience like that of a platform-specific app"; it can be installed and can work offline (#link("https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps")[MDN]).
/ Web app manifest: A JSON file that gives a PWA its name, icons and display mode, so the browser can install it like an app.
/ Service worker: A script the browser runs separately from the page; it sits between the app and the network, so it can serve cached files offline and retry requests later.
/ WebAPK: The Android package Chrome generates when a user installs a PWA, so it appears in the app drawer like a native app (#link("https://web.dev/articles/webapks")[web.dev]).
/ IndexedDB: A database built into the browser for storing large amounts of structured data on the device (#link("https://developer.mozilla.org/en-US/docs/Web/API/IndexedDB_API")[MDN]).
/ Offline-first: A design in which the app reads and writes local data first and synchronises with servers when a connection is available.
/ Local-first software: Software in which the user's own device holds the primary copy of their data, with sync and collaboration added on top (#link("https://www.inkandswitch.com/essay/local-first/")[Ink & Switch]).
/ Queue (outbox): A durable list of pending changes, kept so they can be sent later, for example after the network returns.
/ Idempotent: An operation is idempotent when performing it twice has the same effect as performing it once; retries depend on this.
/ Diff (delta): The set of changes between two versions of some data, as opposed to a full copy.
/ Snapshot: A complete copy of data as it stood at one moment.
/ Source of truth: The copy whose data is treated as correct when copies disagree.
/ Compare-and-swap: An update that succeeds only if the current value is still the one the writer expects, and otherwise fails without changing anything. Git's `push --force-with-lease` works this way.
/ Optimistic concurrency control: Letting writers proceed without locks and detecting at write time whether someone else changed the data first, usually with a version number or compare-and-swap. The losing write is rejected, not silently applied.
/ Version vector: A set of counters, one per replica, attached to a value so that it can be told whether one version descends from another or whether they were written concurrently (DDIA, "Detecting Concurrent Writes").

=== Version control (the sync model's inspiration)
/ Commit: In Git, a snapshot of a project together with a link to its parent commit(s), named by the hash of its content.
/ Repository: In Git, a project's full history (every commit and the content it points to) plus its references, such as branches and tags.
/ Remote: In Git, another copy of the repository that the local one fetches from and pushes to, such as the copy on GitHub. "Remote" is relative: it is always the _other_ repository, seen from the one you are working in (#link("https://git-scm.com/book/en/v2/Git-Basics-Working-with-Remotes")[Pro Git 2.5]).
/ Push, fetch, pull: _Push_ sends local commits to a remote. _Fetch_ downloads a remote's new commits without touching your work. _Pull_ is a fetch followed by a merge (or rebase).
/ Hunk: One block of changed lines in a diff, shown with a few unchanged lines of context around it. A diff or patch is a list of hunks.
/ Merge base: The most recent commit two diverged histories share.
/ Fast-forward: Updating a branch to a newer commit that already contains all of its history, so no merge is needed.
/ Three-way merge: Combining two diverged versions using their merge base: a change on only one side is taken; changes to the same part on both sides are a conflict (#link("https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging")[Pro Git]).
/ Hash function: A function that turns any input into a short fixed-size fingerprint. The same input always gives the same output, a tiny change gives a completely different one, and the input cannot be recovered from it. Git uses SHA-1 (40 hex characters) by default.
/ Content-addressable storage: Storage in which each item's name is the hash of its content, so identical content is stored once and any change produces a new name. Git's object database works this way (#link("https://git-scm.com/book/en/v2/Git-Internals-Git-Objects")[Pro Git 10.2]).
/ Blob: In Git, the stored content of one file, with no name, path or date. Names live in trees.
/ Tree (Git): A Git object listing one folder's entries: mode, type, hash and name of each file (blob) or sub-folder (tree).
/ Merkle tree: A tree in which every node is named by a hash that covers its children's hashes, so the root hash fingerprints everything below it. Git's trees and commits form one.
/ DAG: Directed acyclic graph: nodes joined by one-way arrows with no loops. Git history is a DAG of commits, each pointing to its parent(s).
/ Ref: In Git, a human-readable name for a commit hash, such as a branch or tag. In the default format it is a small file containing the hash (#link("https://git-scm.com/book/en/v2/Git-Internals-Git-References")[Pro Git 10.3]).
/ Branch (Git): A ref under `refs/heads/` that moves forward to each new commit made on it. Creating one copies no files.
/ HEAD: Git's pointer to "where I am now": usually the name of the current branch. When it holds a commit hash directly, it is called a detached HEAD.
/ Remote-tracking branch: A local, read-only record of where a remote's branch was at the last fetch, such as `origin/main`.
/ Staging area (index): Git's record of the next commit, kept in `.git/index`, between the working tree and the last commit. `git add` writes into it. During a merge conflict it holds the base, ours and theirs versions as stages 1, 2 and 3.
/ Packfile: A compressed file holding many Git objects, some stored as deltas against similar objects. A storage optimisation only: every object still reads back whole (#link("https://git-scm.com/book/en/v2/Git-Internals-Packfiles")[Pro Git 10.4]).
/ Bare repository: A Git repository with no working tree, used as a shared central copy that others push to and fetch from.
/ Rebase: Replaying a branch's commits on top of a different commit. Each replayed commit is a new commit with a new hash; the old ones remain until garbage-collected.
/ Reflog: Git's local log of every position a ref has had, used to find commits that no branch points to any more.
/ Non-fast-forward push: A push that Git rejects by default because the local commit does not contain the remote branch's current commit, so accepting it would discard someone else's work.

=== Design and data
/ Adapter: A component that translates between two incompatible interfaces, such as a provider's API and Yumeniwa's own data model.
/ Contract: A precise specification of what each side of an interface provides and expects: inputs, outputs, errors and limits.
/ ER model: Entity–relationship model: a diagram of the things a system stores data about (entities), their attributes and the relationships between them.
/ Entity: A kind of thing the system stores data about, such as a user. Drawn as a rectangle in an ER diagram.
/ Attribute: A property of an entity or of a relationship, such as a record's status.
/ Relationship: An association between entities, such as "a user owns records". It can carry attributes of its own.
/ Cardinality: How many instances of one entity can relate to one instance of another: one-to-one, one-to-many or many-to-many.
/ Primary key: The attribute (or attributes) whose value uniquely identifies each instance.
/ Foreign key: In a relational database, a column whose value must match a primary key in another table. MongoDB does not enforce this: a reference there is just a stored `_id`.
/ Specialisation: In ER modelling, splitting a general entity into subtypes that add their own attributes (its reverse is generalisation).

=== MongoDB data modelling
/ Document: One record in MongoDB: a set of field–value pairs stored as BSON, which can nest objects and arrays.
/ Collection: A group of documents, roughly what a table is in SQL, except that documents in one collection need not share the same fields.
/ `_id` and ObjectId: Every MongoDB document has a unique `_id` field, which is its primary key. By default it is an ObjectId: a 12-byte value whose first 4 bytes are a timestamp (#link("https://www.mongodb.com/docs/manual/reference/method/ObjectId/")[MongoDB docs]).
/ Schema: The declared shape of the data: which fields exist, their types and their rules. MongoDB does not require one; Mongoose adds one in the application.
/ Index: A separate sorted structure that lets the database find documents by a field without scanning the whole collection. It makes reads faster and costs some write time and space (#link("https://www.mongodb.com/docs/manual/indexes/")[MongoDB docs]).
/ Embedding and referencing: The two ways to relate data in MongoDB: keep related data inside the same document (embedding), or store the other document's `_id` and look it up (referencing) (#link("https://www.mongodb.com/docs/manual/data-modeling/")[MongoDB data modelling]).

=== Architecture and documentation
/ Design doc: An informal document written before building that sets out the context, goals and non-goals, the design, the alternatives considered and the trade-offs (#link("https://www.industrialempathy.com/posts/design-docs-at-google/")[Ubl]).
/ Non-goal: Something a reader might reasonably expect the system to do that the design deliberately leaves out.
/ arc42: A free, 12-section template for documenting software architecture (#link("https://arc42.org/overview")[arc42.org]).
/ C4 model: Simon Brown's way of diagramming software architecture at four zoom levels: system context, containers, components and code (#link("https://c4model.com/")[c4model.com]).
/ System context diagram: C4 level 1: the system as one box, with the people who use it and the outside systems it talks to (#link("https://c4model.com/diagrams/system-context")[c4model.com]).
// Container and Component (C4) are added once my answers to the C4 reading questions are in.
/ ADR: Architecture decision record: a short, numbered record of one significant decision (title, status, context, decision, consequences), kept with the project and superseded rather than edited (#link("https://adr.github.io/")[adr.github.io]).
/ UML: Unified Modeling Language: a standard family of software diagrams (class, sequence, activity, state, deployment and others), maintained by the OMG (#link("https://www.omg.org/spec/UML/")[OMG]). C4 and ER are separate notations, not part of UML.
/ Sequence diagram: A UML diagram that shows the messages passed between participants over time, read from top to bottom.
/ Quality scenario: A testable statement of a quality requirement in six parts: source, stimulus, artifact, environment, response and response measure.
/ V-model: A development model that pairs each specification or design stage, on the way down, with a test level, on the way up.
/ Technical debt: The future cost of a shortcut taken now: a quicker solution that will need rework later.

=== Providers and sources (v1)
#note[Facts from research guides 01 and 02 (23 and 31 Oct); check them against each provider's docs again before building.]
/ AniList: Anime and manga database and tracker with a GraphQL API. List writes go through the `SaveMediaListEntry` mutation; auth is OAuth 2.0 (#link("https://docs.anilist.co")[docs]).
/ MyAnimeList (MAL): Anime and manga database and tracker with a REST API (v2) that can update a user's list. Auth is OAuth 2.0 with PKCE; it blocks browser calls (CORS), so it needs a backend relay (#link("https://myanimelist.net/apiconfig/references/api/v2")[docs]).
/ Kitsu: Anime and manga tracker whose API can write library entries (#link("https://kitsu.docs.apiary.io")[docs]).
/ MangaUpdates: Manga and novel database (Baka-Updates) with user lists that the API can change; list writes can answer HTTP 412 with a five-second update delay (#link("https://api.mangaupdates.com")[docs]).
/ MangaDex: Manga site whose API can set a reading status. Today only _personal clients_ exist, usable only by the account that owns them; it has no novel type (#link("https://api.mangadex.org/docs/02-authentication/")[docs]).
/ VNDB: The Visual Novel Database. Its API can read and write a user's list with a token that has the `listwrite` permission (#link("https://api.vndb.org/kana")[docs]).

=== Stack
/ MongoDB: A document database that stores records as JSON-like documents (BSON) in collections.
/ Mongoose: An object-document mapper (ODM) for MongoDB in Node.js: it adds schemas, validation and model methods.
/ Express: A minimal web framework for Node.js that routes HTTP requests through middleware to handlers.
/ React: A JavaScript library for building user interfaces from components.
/ Node.js: A JavaScript runtime built on the V8 engine that runs JavaScript outside the browser.
/ MERN: MongoDB, Express, React and Node.js used together.
