// Yumeniwa "dream garden" (夢庭) palette: the single source of truth for its colours.
// Used by theme.typ here, and copied into KnoTex (src/palette.typ). Keep the two copies identical.
// Written 5 Dec 2026 (Claude, theme work only).
//
// Dark = night garden (sumi-night paper, sakura accent). Light = washi paper, sumi ink.
// Every text colour clears WCAG AA (4.5:1) on paper, on code blocks and on its callout tint.
// Dark is the default. Light copy:  typst compile --input theme=light <file>.typ
//
// Roles: paper (page), code (code blocks, zebra rows), ink (headings, strong), body (running text),
// muted (captions, header, footer), rule (hairlines), accent (rules, markers, spines),
// accent-text (accent dark enough for small text), link, and six callout hues:
// note (neutral), why (reasoning), decision (done / verified), open (open question / caution),
// warn (danger / error), tofill (to do / mechanism).

#let pal-dark = (
  paper: rgb("#16181f"), code: rgb("#1f222b"),
  ink: rgb("#eeebe4"), body: rgb("#d8d5cd"), muted: rgb("#a2a4b2"), rule: rgb("#323645"),
  accent: rgb("#f4a3bc"), accent-text: rgb("#f4a3bc"), link: rgb("#9cb8ff"),
  note: rgb("#a3acbf"), why: rgb("#bba8f5"), decision: rgb("#8fd3a0"),
  open: rgb("#ecc77e"), warn: rgb("#f58a8a"), tofill: rgb("#7fd1d1"),
)
#let pal-light = (
  paper: rgb("#fbf8f2"), code: rgb("#f1ece2"),
  ink: rgb("#1d2027"), body: rgb("#2a2d35"), muted: rgb("#5c606d"), rule: rgb("#dcd4c5"),
  accent: rgb("#c43d68"), accent-text: rgb("#a3304f"), link: rgb("#2c4ba3"),
  note: rgb("#566078"), why: rgb("#6648bd"), decision: rgb("#24693b"),
  open: rgb("#874f04"), warn: rgb("#b3303a"), tofill: rgb("#10666a"),
)

#let dark = sys.inputs.at("theme", default: "dark") != "light"
#let pal = if dark { pal-dark } else { pal-light }
// Always-dark colours, for pages that stay dark in both modes (covers, part openers).
#let night = pal-dark

// Short names
#let paper      = pal.paper
#let ink        = pal.ink        // headings, strong text
#let ink-body   = pal.body       // running text
#let ink-muted  = pal.muted      // captions, header, footer
#let rule-light = pal.rule       // hairlines
#let accent     = pal.accent     // rules, markers, spines
#let accent-dk  = pal.accent-text // accent for small text
#let paper-code = pal.code       // code, inline code, zebra rows
#let link-blue  = pal.link
#let tint(hue)  = color.mix((hue, 12%), (paper, 88%))   // callout and node background
