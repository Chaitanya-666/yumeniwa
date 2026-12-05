// Yumeniwa wiki: the main file. Theme lives in theme/theme.typ; each chapter in chapters/.
// Build: typst compile yumeniwaDocumentation.typ   ·   Live: typst watch yumeniwaDocumentation.typ
#import "theme/theme.typ": *
#show: yumeniwa.with(
  title: "Yumeniwa",
  subtitle: [An otaku media tracker, designed and built from scratch],
  author: "Chaitanya Shinde",
)
#include "chapters/01-problem.typ"
#include "chapters/02-features.typ"
#include "chapters/03-entities.typ"
#include "chapters/04-flows.typ"
#include "chapters/05-api.typ"
#include "chapters/06-non-functional.typ"
#include "chapters/07-glossaryTerms.typ"
#include "chapters/08-systemDesign.typ"   // skeleton by Claude (4 Dec); content mine
// ── Research guides (written by Claude, labelled on their first page) ──
// #include "research/01-byo-providers.typ"
#include "research/02-providers.typ"
// #include "research/03-design-doc-format.typ"   // in yumeniwaResearch.pdf
