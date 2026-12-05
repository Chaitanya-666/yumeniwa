#import "../theme/theme.typ": *
= The problem

_yumeniwa : one single stop leisure tracker for otakus_

== Problem statement
Tracking media items with help of other providers is often unreliable and has a scattered nature when various media items are to be tracked

== Goal in one sentence
Let user be in control of what they want and how they want , for otakus let them track all of their likes in one single place rather than letting it spread over multiple apps , offline only static notes etc

== Problems and how Yumeniwa answers them

=== Dependence on one provider hurts reliability
Many of the tracking apps made for otaku face one problem :
+ they are dependent on one singleservice provider , like anilist or myanimelist
  - (which can face outages at any given time for example 21 October 2026 (most recent): AniList deliberately disabled its public API with HTTP 403 ("temporarily disabled due to severe stability issues") in response to a major PHP security vulnerability ) ,
  - our application solves this by allowing user to integrate multiple surfaces to mitigate this risk such as
    + google drive connector
    + persistent offline backups done frequently these form something called as *Client store* ,  so that data is  always readily stored securely in case even if one of service goes down , ( for efficient backup we try diff based backups  ) , each Client store belongs to *clients* the user is logged in to which sync to a global *Central store* // this idea is mainly drawn out by git github style syncing , recommend to study git internal mechanism in depth to consider this flow

=== No provider, no problem
+ Add and track as you please , even the entries which you add yourself manually
  #note[These aren't synced with providers, but store-based syncing is still allowed.]
these are reffered to as *manual* records , treated differently from *provider* records , you own them they still stay synced across your clients // store now needs to differentiate between either manual record or provider based records

=== Cannot track various media and niches
+ one provider , say anilist can only offer services to track information about anime , manga at best , but what about otakus who like visual novels , gacha games as well , our solution
  - *aggregation* of providers for fetching across various media types
    - #note[V1 is restricted to a tested set of providers only.] With *bring your own providers(added very soon once base functionality works , important core aspect we wish to present as well)*
    - *Only 5 media types initially*
      + Anime
      + Manga
      + Light novel
      + Visual novel
      + Game
// how to address BYO , can i even predict future providers and the format they offer what is meant by contract how to enforce it

=== Bidirectional focused
(Synced across providers only if they allow write access through their API.)
+ ensures data is consistent across client and central stores , google cloud drive , providers etc seamlessly , majority of providers we offer do allow write access we will explicitly disclose which one's dont though

== Stance, status and future scope

Above are the main problems faced by me the developer atleast and what I wish to solve , but beyond that I believe further improvmenets and future scopes I would love to introduce are :
- *add future socialization features:* enabling users to create and engage in social forums and such , let users write extremely rich feedbacks , create dedicated forum pages , discussion groups and so on .
- *extremely robust user taste analyzer:* detailed analytics and building user profile about their tastes ,  adding generative ai features , so that an in depth detailed user profile and analysis is available for further recommendations .
- *Possible media viewer(limited to anime , manga , lightnovels initially):* application shipped with media viewers for anime manga lightnovels user can add their desired content providers of actual media and engage with media and track it at same time
/* == Current limitations and gaps still need to understand

- u cannot fully really on any provider no matter what ? give user the ability to define his own entries manual as well ? these wont be considered for syncing though amongst providers , this niche entry lives seperately saved still in custom data and drive and what not  
- most obvious and important is to enforce a single adaptder contract working for any kind of provider user may bring since version 1 scope is reliable providers shipped + only realiable providers add this gives us room but actual thing using *ANY* provider you being is still tricky , cannot know ahead of time what to display , hmmmm still again not sure if this counts as a major risk / limitation 
- need to determine feasibility of setting up consistent pipeline and custom extension file or format or such a mechanism to  ensure data is consistently maintained 
- conflicts can  arise , say anilist has  one anime as watching , and user has added mal as provider in that due to user migrating from mal to anilist user has that same anime as planning in their ( solution isolation  : entry existing on most  latest platform is picked as default (  we can also let user know that this is choosen is it correct aggregation conflict exists ) or let user solve conflicts by highlighting them )
- initially limited to just anime , manga , lightnovel , visual novel , games 
( many other things like webnovels , doujinshi , live action adaptions , vocaloid etc etc may fall out of scope )
*/
We hope you enjoy it once it's live
