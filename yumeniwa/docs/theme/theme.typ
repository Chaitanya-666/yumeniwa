// Yumeniwa wiki theme: "dream garden" (夢庭). Readable first: larger type, calm palette.
// Import it from the main file:  #import "theme/theme.typ": *   then   #show: yumeniwa
// Rewritten 5 Dec 2026 (Claude, theme work only). Previous Noctalia theme: wiki history before this date.

// ── Palette ─────────────────────────────────────────────────────────────────
// All colours live in palette.typ (shared with KnoTex). Dark is the default; --input theme=light for print.
#import "palette.typ": *

// ── Fonts ───────────────────────────────────────────────────────────────────
// Source Serif 4: large x-height, made for screens. Inter for headings and labels.
#let serif = ("Source Serif 4", "Libertinus Serif", "DejaVu Serif")
#let sans  = ("Inter", "Source Sans 3", "DejaVu Sans")
#let mono  = ("JetBrainsMono NF", "DejaVu Sans Mono")
#let cjk   = ("Noto Serif CJK JP",)

// Sizes in one place
#let size-body    = 11.5pt
#let size-small   = 10pt     // tables, callout bodies
#let size-caption = 9.2pt
#let size-label   = 7.6pt    // small caps labels

// ── Callouts ────────────────────────────────────────────────────────────────
// A tinted panel with a coloured spine and a small label, e.g. #why[...] or #decision(title: "MongoDB")[...]
#let _callout(hue, label, title: none, body) = block(
  width: 100%, breakable: true, above: 1.1em, below: 1.1em,
  fill: tint(hue), stroke: (left: 3pt + hue), radius: (right: 4pt),
  inset: (left: 14pt, right: 12pt, y: 10pt),
  {
    block(sticky: true, above: 0pt, below: 0.85em, {   // sticky: the label never sits alone at a page end
      text(font: sans, size: size-label, weight: 700, tracking: 0.12em, fill: hue)[#upper(label)]
      if title != none { h(0.6em); text(font: sans, size: 10pt, weight: 600, fill: ink)[#title] }
    })
    set text(size: size-small + 0.5pt)
    body
  },
)

#let note(title: none, body)     = _callout(pal.note, "Note", title: title, body)
#let why(title: none, body)      = _callout(pal.why, "Why", title: title, body)
#let decision(title: none, body) = _callout(pal.decision, "Decision", title: title, body)
#let open(title: none, body)     = _callout(pal.open, "Open question", title: title, body)
#let warn(title: none, body)     = _callout(pal.warn, "Watch out", title: title, body)

// A skeleton prompt: what a section needs, and when it counts as done. Delete it once the section is filled.
// #tofill(done: [every must-have is marked v1 or v1.1])[List what is in v1 …]
#let tofill(done: none, body) = _callout(pal.tofill, "To fill", {
  body
  if done != none {
    v(0.3em)
    text(font: sans, size: 9.4pt, weight: 600, fill: ink)[Done when: ]
    done
  }
})

// Opens every research guide, so a reader always knows who wrote it.
#let researchguide(written: none, sources: none) = block(
  width: 100%, inset: (x: 14pt, y: 10pt), radius: 4pt, below: 1.5em,
  fill: paper-code, stroke: 0.6pt + rule-light,
  {
    text(font: sans, size: size-label, weight: 700, tracking: 0.14em, fill: accent-dk)[RESEARCH GUIDE · WRITTEN BY CLAUDE]
    v(0.25em)
    set text(font: sans, size: 9.4pt, fill: ink-muted)
    set par(justify: false)
    [Facts and pointers gathered for me to study. It informs my design; it does not make my decisions.]
    if written != none [ Researched #written.]
    if sources != none [ #sources]
  },
)

// ── Diagrams ────────────────────────────────────────────────────────────────
// #diagram("er.drawio.svg", caption: [Entities and relationships]) <fig:er>
// The leading "/" resolves from the docs/ folder (the project root), so this works from any chapter.
// draw.io SVG exports are recoloured to this theme (dark or light), on a transparent background:
// strong boxes get the accent, lines and weak boxes the muted ink, fills the code tint. The drawing itself is untouched.
// draw.io draws in plain black and white here; its light/dark style overrides are dropped because Typst can't read them.
// Its text comes as black pictures, so each one is used as a stencil (mask) and filled with the ink colour.
#let _diagram-svg(file) = {
  let svg = read("/diagrams/" + file)
  svg = svg.replace(regex("(?s)<foreignObject.*?</foreignObject>"), "")
  svg = svg.replace(regex(" style=\"[^\"]*(?:light-dark|var)\\([^\"]*\""), "")
  svg = svg.replace(regex("<rect fill=\"#ffffff\" width=\"100%\" height=\"100%\"[^>]*/>"), "")
  svg = svg.replace(regex("stroke=\"#000000\" stroke-width=\"2\""), "stroke=\"" + accent.to-hex() + "\" stroke-width=\"1.6\"")
  svg = svg.replace("stroke=\"#000000\"", "stroke=\"" + ink-muted.to-hex() + "\"")
  svg = svg.replace("fill=\"#ffffff\"", "fill=\"" + paper-code.to-hex() + "\"")
  svg = svg.replace("fill=\"#000000\"", "fill=\"" + ink-muted.to-hex() + "\"")
  svg = svg.replace(regex("<image (x=\"[^\"]*\" y=\"([^\"]*)\" width=\"[^\"]*\" height=\"[^\"]*\") xlink:href=\"[^\"]*\"/>"), m => {
    let id = "t" + str(m.start)
    "<g><mask id=\"" + id + "\" mask-type=\"alpha\" style=\"mask-type:alpha\" maskUnits=\"userSpaceOnUse\" " + m.captures.first() + ">" + m.text + "</mask><rect " + m.captures.first() + " fill=\"" + ink.to-hex() + "\" mask=\"url(#" + id + ")\"/></g>"
  })
  bytes(svg)
}
#let diagram(file, caption: none, width: 100%) = figure(
  if file.ends-with(".svg") { image(_diagram-svg(file), format: "svg", width: width) }
  else { image("/diagrams/" + file, width: width) },
  caption: caption,
)

// ── The theme itself ────────────────────────────────────────────────────────
#let yumeniwa(title: "Yumeniwa", subtitle: none, author: none, body) = {
  set document(title: title, author: if author != none { author } else { () })
  set text(font: serif, size: size-body, fill: ink-body, lang: "en", hyphenate: true)
  set par(justify: true, leading: 0.78em, spacing: 1.25em)
  set list(marker: (text(fill: accent)[•], text(fill: accent)[‣], text(fill: accent)[–]), indent: 0.4em, body-indent: 0.6em, spacing: 0.9em)
  set enum(indent: 0.4em, body-indent: 0.6em, spacing: 0.9em,
    numbering: n => text(font: sans, size: 0.86em, weight: 600, fill: accent-dk)[#n.])
  show strong: set text(fill: ink, weight: 650)
  show emph: set text(fill: ink)
  show link: it => if type(it.dest) == str { underline(stroke: 0.5pt + link-blue.transparentize(55%), offset: 2.5pt, text(fill: link-blue, it)) } else { it }

  // Glossary-style term lists (/ Term: definition): sans term, hanging indent, air between entries
  // (pad + a negative shift gives the hanging indent; par(hanging-indent) can't hold nested lists)
  show terms: it => block(above: 1em, below: 1.1em, {
    for (i, item) in it.children.enumerate() {
      if i > 0 { v(0.6em) }
      block(breakable: true, pad(left: 1.4em, {
        set par(justify: false)
        h(-1.4em)
        text(font: sans, size: 10.6pt, weight: 650, fill: ink)[#item.term]
        h(0.6em)
        item.description
      }))
    }
  })

  set page(
    paper: "a4", fill: paper,
    margin: (x: 2.2cm, top: 2.6cm, bottom: 2.4cm),
    header: context {
      let p = here().page()
      let opener = query(heading.where(level: 1)).any(h => h.location().page() == p)
      if p > 2 and not opener {
        let prev = query(heading.where(level: 1).before(here()))
        set text(font: sans, size: 8.4pt, fill: ink-muted)
        grid(columns: (auto, 1fr),
          text(weight: 700, tracking: 0.12em, fill: accent-dk)[#upper(title)],
          align(right)[#if prev.len() > 0 { prev.last().body }])
        v(-0.4em)
        line(length: 100%, stroke: 0.5pt + rule-light)
      }
    },
    footer: context {
      if here().page() > 1 {
        set text(font: sans, size: 8.8pt, fill: ink-muted)
        align(center)[#text(fill: accent)[—] #h(0.5em) #counter(page).display("1") #h(0.5em) #text(fill: accent)[—]]
      }
    },
  )

  // Headings
  set heading(numbering: "1.1")
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    v(1.2cm)
    if it.numbering != none {
      text(font: sans, size: 10pt, weight: 700, tracking: 0.26em, fill: accent-dk)[CHAPTER #counter(heading).display("1")]
      v(0.45em)
    }
    text(font: sans, size: 26pt, weight: 750, fill: ink, hyphenate: false)[#it.body]
    v(0.5em)
    block(width: 100%, height: 2.5pt, {
      place(line(length: 100%, stroke: 0.6pt + rule-light), dy: 1pt)
      place(line(length: 16%, stroke: 2.5pt + accent))
    })
    v(1.1em)
  }
  show heading.where(level: 2): it => block(above: 2em, below: 0.95em, sticky: true, {
    text(font: sans, size: 15.5pt, weight: 700, fill: ink, hyphenate: false)[
      #if it.numbering != none [#text(fill: accent-dk)[#counter(heading).display()] #h(0.35em)]#it.body]
    v(-0.5em)
    line(length: 2.4em, stroke: 1.6pt + accent)
  })
  show heading.where(level: 3): it => block(above: 1.6em, below: 0.8em, sticky: true,
    text(font: sans, size: 12.8pt, weight: 650, fill: ink, hyphenate: false)[#it.body])
  show heading.where(level: 4): it => block(above: 1.3em, below: 0.7em, sticky: true,
    text(font: sans, size: 11.4pt, weight: 600, fill: ink-muted, hyphenate: false)[#it.body])

  // Code
  show raw: set text(font: mono, size: 9.6pt, ligatures: false)
  show raw.where(block: true): it => block(
    width: 100%, breakable: true, above: 1.1em, below: 1.1em,
    fill: paper-code, stroke: (left: 2.5pt + accent, rest: 0.5pt + rule-light), radius: (right: 4pt),
    inset: (left: 13pt, right: 12pt, y: 10pt),
    {
      if it.lang != none and it.lang != "text" {
        place(top + right, dx: 2pt, dy: -3pt,
          text(font: sans, size: 7pt, weight: 700, tracking: 0.12em, fill: ink-muted)[#upper(it.lang)])
      }
      set par(justify: false, leading: 0.6em)
      it
    },
  )
  show raw.where(block: false): it => highlight(fill: paper-code, extent: 1.8pt,
    top-edge: "ascender", bottom-edge: "descender", radius: 2pt, text(fill: ink, it))

  // Tables: sans header on a tinted band, hairline rules, zebra rows, roomier cells
  set table(inset: (x: 8pt, y: 6.5pt),
    fill: (x, y) => if y == 0 { tint(accent) } else if calc.even(y) { paper-code },
    stroke: (x, y) => (bottom: 0.5pt + rule-light, top: if y == 0 { 1.2pt + accent } else { none }))
  show table: set text(size: size-small)
  show table: set par(justify: false, leading: 0.65em)
  show table.cell.where(y: 0): set text(font: sans, size: 9.4pt, weight: 650, fill: ink)

  // Figures
  show figure: set block(above: 1.5em, below: 1.5em)
  show figure.caption: it => text(font: sans, size: size-caption, fill: ink-muted)[
    #text(weight: 700, fill: accent-dk)[#it.supplement #context it.counter.display(it.numbering)] #h(0.3em) #it.body]

  // Title page
  page(header: none, footer: none, {
    place(top + right, dx: 0.6cm, dy: 1.2cm,
      text(font: cjk, size: 120pt, weight: 700, fill: accent.transparentize(84%))[夢庭])
    v(5.2cm)
    text(font: sans, size: 10pt, weight: 700, tracking: 0.32em, fill: accent-dk)[PROJECT WIKI]
    v(0.6em)
    text(font: sans, size: 48pt, weight: 800, fill: ink)[#title]
    v(0.1em)
    line(length: 3.2cm, stroke: 3.5pt + accent)
    if subtitle != none {
      v(0.7em)
      text(font: serif, size: 16pt, style: "italic", fill: ink-muted)[#subtitle]
    }
    v(1fr)
    set text(font: sans, size: 10pt, fill: ink-muted)
    if author != none [#text(weight: 700, fill: ink)[#author] #linebreak()]
    [Built #datetime.today().display("[day] [month repr:long] [year]")]
  })

  // Contents
  page(header: none, {
    text(font: sans, size: 10pt, weight: 700, tracking: 0.28em, fill: accent-dk)[CONTENTS]
    v(0.3em)
    line(length: 16%, stroke: 2.5pt + accent)
    v(0.8em)
    set text(size: 11pt)
    show outline.entry.where(level: 1): it => {
      v(0.7em)
      text(font: sans, weight: 650, fill: ink, it)
    }
    outline(title: none, depth: 2, indent: 1.4em)
  })

  body
}
