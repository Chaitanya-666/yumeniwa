#import "../theme/theme.typ": *

= Entities and relationships
// Each entity, its fields, how they relate. ER diagram: #diagram("er.drawio.svg", caption: [...])
#note[mongodb is being used behind the scenes all pk are essentially document id mongo is providing , explicit keys will be shown when and as needed ]
== Entities and relationships
=== Entities
+ user
+ provider
  - essentials ( one type each hardcoded and cannot be unselected , select atleast one type enforced )
  - byo : future scope
+ storeRecord ( versioning defined here , fixed types decided already)
  - manual
  - provided
  - gameRecord (handled very carefully because of limitations found in research, mostly manual entry with a helper hook of autofetch from steamwebapi )
+ store
  - client store
  - Central store
+ outbox queue
=== Explicit relationships
=== Trivial relationships
=== How everyone reacts with each other

/*
- user : trivial with all relevant fields , user auth and all that holds great importance , this is a full fledged aggregation tracker , building and maintaining user profile is of importance to us , proper standard to maintain here 
- media entities ( further categorized into sub entities ) ( notice the overlap between all media types some fields are gonna be common only fields depending on type will be changed slightly or reworded at best  ) ( again solved the question of mongo vs psql a shame though i wanted to try out postgre  too )
- anime : with all of its relevant fields 
- manga : with  relevant fields 
- visual novel : with  relevant fields 
- light novels : with  relevant fields 
- game : with  relevant fields 
- webnovel if possible : with  relevant fields 
*/

