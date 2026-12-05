#import "../theme/theme.typ": *

= Main flows
#note[TBD]
// Each flow, step by step.

/*
== base flow 
// 5. The API surface: which routes exist, not their code
- standard onboarding : 
  - user auths properly 
  - our app gives  tour and guide on how to use
  - default aggregators option to choose is presented and disabled , option to connnect to drive and or local extension persistent backup setting , frequencies , how and where to save more like drive , etc 
- user starts using the application normally , auth related stuff and all profile should be maintiaiined and open export options to maintain personal backups aswell 

== for any media item 
- a CRUD operation associated with it 
- associated thing tagged and identified by provider , type , 
- hot updates done to that only agregator
- handling conflict is important aspect by heuristic treat latest entry in whatever aggregator as source of truth , also highlight user action for that media user has to clarify later which aggregator's version to be treated as true 
- true version further processed onwards 
- diff based dispatcher based updates  done to other providers and client store and cloud copy 

=== IN THIS MANNER A CENTRAL STORE IS MAINTAINED BY OUR APP , OTHER AGGREGATORS ARE UPDATED FURTHER LATER FROM ACCORDING TO THAT 
=== IN SIMPLE WORDS : INPUT ALL DATA -> RESOLVE CONFLICTS CONFIRM -> THIS FORMS OUR SOURCE OF TRUTH -> TREAT EVERYTHING ACCORDING TO THIS SOURCE OF TRUTH 

== offline only but later network connects 
- queuing of incremental updates and dispatch them to online services later  when network connection is available 
- offline version which app holds is always live , this is source of truth others aggregators and cloud sync from this reality when network later reconnects 
- this is intention behind between *giving user  more control and true reliability is what u have constantly locally* 

== network exists but is extremely flaky 
recommended to handle like above , some types be exempt for this , since our main 

== state maintainence 
- diff based data maintained or write entire copy first then replace mechanism , first one ideally preffered 
*/
