#import "../theme/theme.typ": *

= Entities and relationships
// Decisions, drawing and reasons are mine (30 Dec 2026). Written down by Claude the same evening, on my request,
// from what I said while working it out. Quotes are my own words, spelling tidied.

#note[I made these decisions and drew the diagram on 30 December 2026. Claude wrote this chapter down that evening, on my request, from my own words. Lines in quotation marks are what I said, with the spelling tidied.]

The whole model in one breath: *a user has one central store and one or more clients. Each client has its own store and its own Synced note. A user has many entries, and every entry points to one shared record.*

== The diagram

#diagram("yumeniwa-initial.svg", caption: [First ER of Yumeniwa. Source: `diagrams/yumeniwa.drawio`, page `ER-DIAG`.]) <fig:er>

It is a rough version on purpose: names, relations and only the attributes that needed an argument. Every strong entity has an ID (MongoDB's document ID), so IDs are not drawn. A double border marks a weak entity, one that means nothing without its owner.

== The entities

#table(
  columns: (1.05fr, 2.3fr, 2.3fr),
  table.header([Entity], [What it is], [Why it exists]),
  [*User*], [The person whose list it is.], [Friends will use the app too, so every entry needs an owner. At first I left the user implicit; now it is drawn.],
  [*Client*], [Yumeniwa on one device: a phone, a laptop.], [One user has several, and each must work alone when there is no network.],
  [*clientStore*], [The client's own copy, kept on the device.], [Offline use. Weak: no client, no client store.],
  [*clientSynced*], [The client's private note of what it and the central store last agreed on.], [Without it, nobody can tell which side changed. Weak, for the same reason.],
  [*Centralstore*], [The user's copy in the cloud.], [The source of truth (ADR-004). Clients only ever talk to it, never to each other.],
  [*Record*], [Known facts about a title: name, description, `recordType`, `providedBy`.], [Facts are the same for everybody, so they are kept once and shared.],
  [*userEntry*], [What that title means to one user: status, score, notes, start and end date.], ["Per user, strictly isolated by nature." This is what the app is really for.],
)

== The relations, and why each cardinality

The symbol next to a box counts that box. The part nearest the box is the most, the part behind it the least.

#table(
  columns: (auto, 1fr, auto, 1fr),
  table.header([Symbol], [Means], [Symbol], [Means]),
  [`||`], [exactly one], [`|<`], [one or more],
  [`○|`], [zero or one], [`○<`], [zero or more],
)

Cardinality does not mean "at a time". It means "in total, ever": a user adds entries one by one, but has two hundred after a year.

#table(
  columns: (1.5fr, 1.35fr, 2.9fr),
  table.header([Relation], [Cardinality], [Why]),
  [User, Centralstore], [one to one], [One user has one truth. Two would bring back the problem the central store solves.],
  [User, Client], [one to one or more], [A person has a phone and a laptop, and uses the app through at least one client.],
  [Centralstore, Client], [one to one or more], [The same clients seen from the cloud. It is the client that belongs to the central store, not the client's store.],
  [Client, clientStore], [one to one], [Each device has its own local copy.],
  [Client, clientSynced], [one to one], [Each device remembers its own last agreement. Never shared, see below.],
  [User, userEntry], [one to zero or more], [A new user has an empty list. An entry always belongs to exactly one user.],
  [Record, userEntry], [one to zero or more], [A title can be in nobody's list or in many. An entry points to exactly one title, through `recordId`.],
  [Centralstore, userEntry], [zero or one to zero or more], [An entry made on a train is on the phone, but not in the central store yet.],
  [clientStore, userEntry], [zero or more to zero or more], [The same entry sits on the phone and the laptop, or on neither when a device was off or lost.],
)

#warn(title: "The rule no symbol can show")[
  *An entry must exist in at least one store.* Both store relations are optional, so the drawing alone would also allow an entry that exists nowhere. The rule is written in a note on the diagram.
]

== Decisions: why, and why not

=== Every device keeps its own Synced

Two copies that differ cannot say who changed. My phone says episode 12, my laptop says 10: did the phone move forward, or did somebody correct the laptop? A third value answers it, the one both sides last agreed on. My reasoning: "earlier it was synced, so it has to be 10. We found Synced equals laptop, then it means surely mobile is updated."

#table(
  columns: (auto, auto, auto, 1.5fr, 1.7fr),
  table.header([Synced], [Device], [Central], [Who moved], [What happens]),
  [10], [*12*], [10], [the device], [send it],
  [10], [10], [*12*], [the central store], [take it],
  [10], [*12*], [*12*], [both, to the same value], [no question; move Synced],
  [10], [*11*], [*12*], [both, differently], [a conflict: ask the user, as git does (ADR-007)],
)

#decision(title: "One Synced per device, never one for all")[
  *Why:* the laptop is offline at 10, the phone syncs 12. A shared Synced would now say 12. When the laptop returns, untouched, the rule would read "the laptop changed 12 to 10" and send the 10. My 12 is gone. With its own Synced, still 10, the laptop sees that the central store moved, and takes the 12.

  *My worry was recursion:* "wouldn't there be another problem of keeping the synced stuff synced as well?" No, because it is private. One device writes it and the same device reads it. A shared one is what would need syncing.
]

#decision(title: "Synced moves only after the central store replies")[
  *Why:* if it moved on sending and the request got lost, the phone would believe in an agreement that never happened, and would then replace its own 12 with the old 10. Moving after the reply can at worst send 12 twice, and "it's just overwriting": 12 over 12 changes nothing.

  *What it needs:* sending the result ("set to 12"), not the step ("add one"). A late repeat could still overwrite a newer value, which is an open question below.
]

This is the idea behind Dropbox's sync engine, with its remote, local and synced trees (#link("https://dropbox.tech/infrastructure/-testing-our-new-sync-engine")[Testing sync at Dropbox], "Protocol and data model").

=== Record and userEntry are two boxes

I began with one Record that held everything. It fell apart with a second user: "one user thinks this is great, status repeating with 10/10, the other says this is garbage, dropped with 0/10. No way you can share that."

#table(
  columns: (1.1fr, 2fr, 2fr),
  table.header([], [Record], [userEntry]),
  [Holds], [known facts], [what it literally means to that user],
  [Shared?], [yes, by everyone], [never],
  [Changed by], [the provider], [the user],
  [Example], [name, description, total episodes], [status, score, the episode I am on],
)

#decision(title: "Split them")[
  *Why:* a corrected description or episode count is fixed once, not in every user's copy. And who may change a field follows from the box it is in: "AniList has `totalEps`, `episodeOn` is what I change."

  *Why not one box:* it is less to build and easier to read offline, but facts and progress would be mixed in one place, and every field would need a mark saying who owns it.

  *Cost:* a device needs both boxes to show one title offline.
]

`startDate` and `endDate` belong to the entry. They say when *I* started and finished, not when it aired: "I started a light novel on 30 December, I am done with it on 31 December. That's what that date is for."

=== One entry per user per title

#decision(title: "Composite key (recordId, userId)")[
  *Why:* the pair already says everything: whose entry, about which title. The database can then refuse a second one. It also helps offline: if my phone and my laptop both add the same title, both make the *same* entry instead of two.

  *Cost:* rewatching cannot be a second entry.
]

=== A record's type and provider decide its extra fields

"Seeing the record type injects record-specific stuff", and the provider does the same for its own. The two are independent: 4 types and 2 providers are 4 + 2 small groups of fields, not 8 combinations.

- *By type.* An anime has episodes, a manga has chapters and volumes. Genre is type-specific too: anime and manga genres differ only slightly, but "shounen vs denpa" are nowhere near each other, so there is no single genre list.
- *By provider.* Every record has exactly one `providedBy`. "AniList stuff is AniList stuff": providers never affect each other, and anything special to one, such as AniList's score formats, stays inside its own template. This agrees with ADR-014.

=== Manual entries use a template, not a form builder

`MANUAL` means one thing: do not sync this with any provider. It stays with the user and their clients. To fill it in, the user picks a familiar template, for example AniList's fields, and everything in it stays editable, since no provider will ever correct it.

*Why not let users design their own form?* "That's a headache for us and trouble later to debug." A template gives most of the comfort with layouts that already exist.

=== Not rated is NULL, never 0

A zero is an opinion, NULL is no opinion yet. With one title rated 8 and one not rated, storing 0 gives an average of 4; storing NULL gives 8.

== What the providers really offer

Every provider has a status, a score and notes, so the *fields* belong to every entry. The allowed *values* differ, so they depend on the provider. Checked in their API documentation on 30 December 2026. MyAnimeList is not a v1 provider (ADR-001) and is here only for comparison.

#table(
  columns: (0.75fr, 1.7fr, 1.7fr, 1.7fr),
  table.header([], [AniList], [VNDB], [MyAnimeList]),
  [Status], [one of `CURRENT`, `PLANNING`, `COMPLETED`, `DROPPED`, `PAUSED`, `REPEATING`], [labels, several at once: Playing, Finished, Stalled, Dropped, Wishlist, Blacklist, and the user's own], [`watching` or `reading`, `completed`, `on_hold`, `dropped`, `plan_to_watch` or `plan_to_read`; rewatching is a separate flag],
  [Score], [five formats, chosen by each user], [10 to 100, null for no vote], [0 to 10],
  [Notes], [`notes`], [`notes`], [`comments`],
)

Sources: #link("https://docs.anilist.co/reference/object/medialist")[AniList MediaList], #link("https://api.vndb.org/kana")[VNDB API], #link("https://myanimelist.net/apiconfig/references/api/v2")[MyAnimeList API].

== Still open

#open(title: "Sync")[
  - Is a conflict decided per field or per whole entry? Chapter 2 says field.
  - Which fields only make sense together? Episode 12 of 12 and status "dropped" merge without a conflict.
  - Should a change say which device made it, so that the screen can show "12 from your phone"?
  - Where does a conflict wait if the user closes the app without choosing?
  - Is Synced a full copy or only a version number?
  - How does the central store notice a late repeat of 12 after a newer 13? My idea is a lock while it is processing. The alternative is a version check.
  - What stays behind after a delete?
]

#open(title: "Records and entries")[
  - A manual title has no provider. If records are shared, who may see and edit its record?
  - Do I store a provider's own status and score, or my own list and translate? Translating can drift: 87 out of 100 becomes 9 out of 10, and comes back as 90.
  - AniList seems to use 0 for "no score". What is sent for a real 0/10?
  - Do provider facts ever cause a conflict, or does the newest simply win?
  - If I edit my progress on AniList's website, AniList behaves like one more device. How is that handled?
  - ADR-008 says the app exists for its one user. This model is for me and a few friends.
]

*Not drawn yet:* the fields for each of the four media types (such as episode or chapter progress), the provider and the user's connection to it, and the outbox queue of ADR-005. In earlier chapters, "record" often still means what is now called userEntry.

/* My first notes for this chapter, kept for reference
- user : trivial with all relevant fields , user auth and all that holds great importance , this is a full fledged aggregation tracker , building and maintaining user profile is of importance to us , proper standard to maintain here 
- media entities ( further categorized into sub entities ) ( notice the overlap between all media types some fields are gonna be common only fields depending on type will be changed slightly or reworded at best  ) ( again solved the question of mongo vs psql a shame though i wanted to try out postgre  too )
- anime : with all of its relevant fields 
- manga : with  relevant fields 
- visual novel : with  relevant fields 
- light novels : with  relevant fields 
- webnovel if possible : with  relevant fields 
- provider : essentials ( one type each hardcoded and cannot be unselected , select atleast one type enforced ) , byo : future scope
- storeRecord ( versioning defined here , fixed types decided already) : manual , provided
- store : client store , central store
- outbox queue
*/
