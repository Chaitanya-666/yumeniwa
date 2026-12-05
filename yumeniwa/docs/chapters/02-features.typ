#import "../theme/theme.typ": *
= Features
// Use cases: what a user can do.
== Guaranteed planned features for initial V1 rollout
#note[Considered from the perspective of version V1.]
=== Must have / Functional requirements
+ Proper Efficient Syncing mechanism across *Central* store and *Client* store
  - uses git style syncing mechanism where clients are remote systems syncing with a single source of truth maintained by user ( concepts of central store and client store are born from these )
+ Should work for user who wishes to track manually with no providers
  - manual entry mechanism this tracked seperately from thing maintained and managed by providers i.e anilist mal etc
// mechanism to track is this record by some provider or is it by user manually
+ Functional offline (implemented by say queueing system ) , for cases such as weak network , or no network at all , sync when connectivity is restored
//   - strong connection of minimum say 1mbps needed else queue first then enqueue one by one verify on both side and empty queue
+ persistent version based local copies maintained (solves key issue of *reliability* we wish to address)
  - copies or versioning is for each record , record is basis for versioning deltas are based on these records , more precisely explaining with git as a reference
+ #figure(
    table(
      columns: (auto, 1fr),
      [Git], [Yumeniwa],
      [line / hunk (merge unit)], [record field(s)],
      [file], [record],
      [merge base], [record base-version snapshot],
      [commit], [outbox push batch],
    ),
    caption: [Versioning and merge granularity.],
  )
+ Tracks atleast 5 fixed media types such as
  + Anime
  + Manga
  + Light novel
  + Visual novel
  + Games
+ Shipped with essential providers :
  - confirmed providers are
    - For anime / light-novels / manga
      - anilist
      - myanimelist
      - kitsu
      - vndb
      - mangaUpdates
      - mangadex
    - For visual novel
      - VNDB
    - Games ( no explicit found mostly tracking to get meta and manual tracking )
      - rich shape was observed we define for tracking a game as typical shape for leisure record + diary of play , status ( current , playing , completed , ongoing , etc ) , hours played , achievements , etc
    - Depending on genre some games are liveservice while others being buy and complete at your own pace , mostly suggested for user to manually track but let tools allow to complete metadata / data information to be autocompleted by tools
    - Confirmed source(s) to get information thus from
      - SteamWebAPI
  - Exhaustive : covers enough width of media types they advertise
  - Allow api / easy auth : So that integration with our application is possible and easy
+ Specifically for gameRecord since the mechanism and flow is mostly manual entry and define your rich shape , we introduce a *hook* when making manual entry typical trivials autofilled by SteamWebAPI as needed , further things fine grained and controlled by the end user
(Below is the obvious requirement but we state it anyway as)
+ Bidirectional Sync : ensure not only stores are synced but the data is obviously synced with providers themselves
=== Nice to have
+ *BYO(Bring Your Own Providers)* : Gives user the ability to bring their own provider / tracking service and plug it in our application for proper syncing
== Planned for versions which will come out soon after base version
+ Google drive connector support for dedicated personal cloud backups
+ social forums , groups , communities
+ User Taste analyzer
+ media viewers
