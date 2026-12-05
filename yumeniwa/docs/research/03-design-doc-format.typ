#import "/theme/theme.typ": *

= Research: How to Write Yumeniwa's System Design

#researchguide(written: "4 December 2026", sources: [From the primary sources linked in each section: Malte Ubl's "Design Docs at Google", arc42.org, c4model.com, Michael Nygard's ADR post. The template in Chapter 8 (_System design_) follows this guide. It gives prompts only; the content is mine to write.])

== Why write a design doc at all

Malte Ubl, who wrote Google's internal design-doc guidance, says a design doc exists to catch design problems *while changes are still cheap*, to reach agreement before the build, and to leave a record of *why* the system looks the way it does (#link("https://www.industrialempathy.com/posts/design-docs-at-google/")[Ubl, "Design Docs at Google"]). For a solo build the readers are future-me and the reviewer. The rule that matters most: the doc is about _trade-offs_. A section that only says what was chosen, and not what it cost or what else was possible, is not finished.

Two more of Ubl's points apply directly:
- *No code in the doc*, except to explain a new algorithm. A design describes boxes, data and decisions; the code comes later and changes faster.
- *Not every project needs one.* It pays off when the solution is unclear or the trade-offs are real. Yumeniwa's sync and offline story is both.

== Four formats, and what each is good for

#table(
  columns: (auto, 1.3fr, 1.2fr),
  [Format], [What it is], [What to take from it],
  [#link("https://www.industrialempathy.com/posts/design-docs-at-google/")[Google-style design doc]], [An informal doc: context and scope, goals and *non-goals*, the design, *alternatives considered*, cross-cutting concerns (security, privacy, observability)], [Non-goals (what v1 will deliberately *not* do) and "alternatives considered" for every big choice],
  [#link("https://arc42.org/overview")[arc42]], [A 12-section template for architecture docs: 1 Introduction and goals · 2 Constraints · 3 Context and scope · 4 Solution strategy · 5 Building block view · 6 Runtime view · 7 Deployment view · 8 Cross-cutting concepts · 9 Architecture decisions · 10 Quality requirements · 11 Risks and technical debt · 12 Glossary], [The *skeleton*. Every section is optional; arc42 says to tailor it. Per-section tips and examples: #link("https://docs.arc42.org/home/")[docs.arc42.org]],
  [#link("https://c4model.com/")[C4 model] (Simon Brown)], [Four zoom levels of diagrams: *Context* (the system, its users, the outside systems) → *Containers* (the separately running apps and data stores) → *Components* (the parts inside one container) → Code (optional, usually skipped)], [The *diagrams*. One per level, each with a legend. It fits arc42 sections 3 and 5],
  [#link("https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions")[ADRs] (Michael Nygard, 2011)], [Architecture Decision Records: one short record per significant decision with *Title, Status, Context, Decision, Consequences*, kept in the repo and never edited after acceptance (a new ADR supersedes an old one)], [The *decision log*. It is the "why" the reviewer will ask about, line by line. See also #link("https://martinfowler.com/bliki/ArchitectureDecisionRecord.html")[Fowler on ADRs]],
)

#note(title: [The formal standards])[IEEE 1016 (software design descriptions) and ISO/IEC/IEEE 42010 (architecture descriptions) are what arc42 and C4 simplify. They are worth knowing by name for a viva or interview, but too heavy for a 4-week solo build.]

== What Chapter 8 uses: arc42 trimmed, plus C4, ADRs and the V-model

Chapter 8 takes the arc42 order, swaps in C4 diagrams for the building-block view, uses Nygard-style ADRs for decisions, adds Ubl's goals/non-goals, and ends with a test plan by level (my V-model + iterative decision from 1 Nov). Some arc42 sections already have a home in my SRS chapters, so Chapter 8 points to them instead of repeating them:

#table(
  columns: (auto, auto, 1fr),
  [arc42 section], [Where it lives], [What it adds over the SRS],
  [1 Goals], [Ch 8 §1–2 (+ Ch 1, Ch 2)], [The v1 cut and the non-goals],
  [2 Constraints], [Ch 8 §3], [What is fixed and not up for choice],
  [3 Context and scope], [Ch 8 §4], [C4 level 1 diagram],
  [4 Solution strategy], [Ch 8 §5], [The 3–5 key ideas, in one page],
  [5 Building blocks], [Ch 8 §6–7], [C4 levels 2 and 3],
  [Data model], [Ch 3], [Ch 3 grows from entities into the physical schema: collections, fields, indexes, which store owns what],
  [Interfaces], [Ch 5], [Ch 5 grows into the API contract: request/response shapes, errors, auth],
  [6 Runtime view], [Ch 4], [Ch 4 grows into sequence diagrams, *including failure paths*],
  [7 Deployment view], [Ch 8 §8], [Where each container runs, how it gets there],
  [8 Cross-cutting concepts], [Ch 8 §9], [Auth, errors, logging, config, sync and the rest, decided once for the whole system],
  [9 Decisions], [Ch 8 §10], [ADR log],
  [10 Quality requirements], [Ch 6], [Ch 6 grows into measurable quality scenarios],
  [11 Risks and debt], [Ch 8 §11], [What could sink v1, and shortcuts taken knowingly],
  [12 Glossary], [Ch 7], [Already exists],
  [(V-model)], [Ch 8 §12], [Which test level checks which part of the design],
  [(Plan)], [Ch 8 §13], [Iterations and hours up to 30 Dec],
)

== What is needed from me, section by section

Each section in Chapter 8 opens with a *To fill* box (what goes there and when it counts as done). Before writing, these are the inputs only I can supply:

+ *The v1 cut* and the definition of "shipped" (owed since 4 Dec). Everything below depends on it.
+ *Constraints* I accept as given: time, money for hosting, the stack already decided, provider terms and limits (research guide 02).
+ *A decision for every box and arrow* in the C4 diagrams: what it is responsible for and what data it owns. If I cannot say what a box owns, the box is not designed yet.
+ *For every big choice, at least one alternative I rejected and why* (Ubl). This feeds the ADR log.
+ *Failure behaviour*: for each runtime flow, what happens when the network drops, a provider returns 429 or 5xx, or two clients disagree.
+ *Numbers* for each quality goal (how fast, how much data, how long offline) so they can be tested.
+ *The test pairing*: which test level (from my Software Testing notes) verifies which design level, and when those tests get written.

== Order to fill it in

Fill from outside in, then down: §1 scope → §2 goals → §3 constraints → §4 context → §5 strategy → §6 containers → Ch 3 data model → Ch 5 interfaces → Ch 4 runtime flows → §9 cross-cutting → §7 components → §8 deployment → Ch 6 quality scenarios → §11 risks → §12 test plan → §13 plan. Write an ADR (§10) the moment a decision is made, not at the end.

#warn(title: [Traps])[
- *Designing v1.1 into v1.* If a box exists only for a later feature, it costs time now and gets no tests.
- *Diagrams without a legend.* C4 asks every diagram to have a key and a title saying what it shows (#link("https://c4model.com/diagrams/notation")[C4 notation]).
- *Only the happy path.* The interesting part of Yumeniwa is what happens when things fail.
- *A doc that goes stale.* When the build forces a change, update the doc and add an ADR in the same commit.
]

== Tools

- Diagrams: draw.io ships C4 shapes (#link("https://www.drawio.com/blog/c4-modelling")[draw.io: C4 modelling]). Export as `.drawio.svg` into `docs/diagrams/` and place with `#diagram("name.drawio.svg", caption: [...])`.
- Sequence diagrams: draw.io too, or any tool that exports SVG.

== Reading list

+ #link("https://www.industrialempathy.com/posts/design-docs-at-google/")[Malte Ubl, "Design Docs at Google"]: the whole post (about 15 min).
+ #link("https://arc42.org/overview")[arc42 overview], then the tips page for each section as I fill it in (#link("https://docs.arc42.org/home/")[docs.arc42.org]).
+ #link("https://c4model.com/")[c4model.com]: the pages on the context, container and component diagrams, and the notation page.
+ #link("https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions")[Michael Nygard, "Documenting Architecture Decisions"]: short; read it before writing ADR-001.
+ My Software Testing notes on the V-model, for §12.
