// Structograms (Nassi-Shneiderman diagrams, DIN 66261) from the pseudocode of
// StruktoLab (https://struktolab.openpatch.org) or from a StruktoLab file.
// Colours, labels and the geometry of branches and loops follow the
// StruktoLab renderer, so a diagram looks the same in the editor and in print.

#let _keywords = (
  de: (
    "if": "falls", "else": "sonst", "repeat": "wiederhole", "while": "solange", "for": "für",
    "switch": "unterscheide", "case": "fall", "function": "funktion", "try": "versuche",
    "catch": "fange", "input": "eingabe", "output": "ausgabe", "true": "Wahr", "false": "Falsch",
    "default": "Sonst",
  ),
  en: (
    "if": "if", "else": "else", "repeat": "repeat", "while": "while", "for": "for",
    "switch": "switch", "case": "case", "function": "function", "try": "try",
    "catch": "catch", "input": "input", "output": "output", "true": "True", "false": "False",
    "default": "Default",
  ),
)

#let _colors = (
  color: (
    task: rgb(253, 237, 206), loop: rgb(220, 239, 231), branch: rgb(250, 218, 209),
    function: white,
  ),
  bw: (task: white, loop: white, branch: white, function: white),
  greyscale: (task: rgb(250, 250, 250), loop: rgb(245, 245, 245), branch: rgb(240, 240, 240), function: white),
)

#let _group-of(kind) = if kind in ("task", "input", "output") { "task" } else if kind in ("while", "for", "until") {
  "loop"
} else if kind in ("if", "switch", "try") { "branch" } else { "function" }

// ---------------------------------------------------------------------------
// Pseudocode parser (same grammar as StruktoLab's pseudocode-parser.js)

#let _esc(s) = s.replace(regex("[.*+?^${}()|\\[\\]\\\\]"), m => "\\" + m.text)

#let _tokenize(source) = (
  source
    .split("\n")
    .map(l => l.replace("\t", "    ").trim(at: end))
    .filter(l => l.trim() != "" and not l.trim().starts-with("#"))
    .map(l => (text: l.trim(), indent: l.len() - l.trim(at: start).len()))
)

// Lines at indent `base` with the deeper lines that follow them as children.
#let _group(lines, base) = {
  let blocks = ()
  let i = 0
  while i < lines.len() {
    let line = lines.at(i)
    if line.indent < base { break }
    if line.indent > base { i += 1; continue }
    let children = ()
    i += 1
    while i < lines.len() and lines.at(i).indent > base {
      children.push(lines.at(i))
      i += 1
    }
    blocks.push((text: line.text, children: children))
  }
  blocks
}

#let _strip-colon(t) = if t.ends-with(":") { t.slice(0, -1).trim() } else { t }

// "x > 0 [0.7, 0.3]" → ("x > 0", (0.7, 0.3))
#let _widths(t) = {
  let m = t.match(regex("^(.*?)\\s+\\[([0-9.,\\s]+)\\]\\s*$"))
  if m == none { (t, none) } else {
    (m.captures.at(0).trim(), m.captures.at(1).split(",").map(s => s.trim()).filter(s => s != "").map(float))
  }
}

// A lone string literal loses its quotes; an expression is kept as written.
#let _io-text(arg) = {
  let a = arg.trim()
  let m = a.match(regex("^\"([^\"]*)\"$"))
  if m == none { a } else { m.captures.first() }
}

#let _parse(lines, kw) = {
  if lines.len() == 0 { return () }
  let base = calc.min(..lines.map(l => l.indent))
  let blocks = _group(lines, base)
  let k = kw
  let re(p) = regex("(?i)" + p)
  let r-try = re("^" + _esc(k.at("try")) + "\\s*:$")
  let r-catch = re("^" + _esc(k.at("catch")) + "\\s+(.*)$")
  let r-if = re("^" + _esc(k.at("if")) + "\\s+(.+):$")
  let r-else = re("^" + _esc(k.at("else")) + "\\s*:$")
  let r-repeat = re("^" + _esc(k.at("repeat")) + "\\s*:$")
  let r-until = re("^" + _esc(k.at("while")) + "\\s+(.+)$")
  let r-for = re("^" + _esc(k.at("repeat")) + "\\s+" + _esc(k.at("for")) + "\\s+(.+):$")
  let r-while = re("^" + _esc(k.at("repeat")) + "\\s+" + _esc(k.at("while")) + "\\s+(.+):$")
  let r-func = re("^" + _esc(k.at("function")) + "\\s+(\\w+)\\s*\\(([^)]*)\\)\\s*:$")
  let r-switch = re("^" + _esc(k.at("switch")) + "\\s+(.+):$")
  let r-case = re("^" + _esc(k.at("case")) + "\\s+(.+):$")
  let r-input = re("^" + _esc(k.at("input")) + "\\s*\\((.*)\\)$")
  let r-output = re("^" + _esc(k.at("output")) + "\\s*\\((.*)\\)$")

  let nodes = ()
  let i = 0
  while i < blocks.len() {
    let b = blocks.at(i)
    let t = b.text
    let next = blocks.at(i + 1, default: none)
    let body = _parse(b.children, kw)
    let m = none
    if t.match(r-try) != none and next != none and next.text.match(r-catch) != none {
      nodes.push((kind: "try", body: body, catch-text: _strip-colon(next.text.match(r-catch).captures.first()),
        catch-body: _parse(next.children, kw)))
      i += 2
    } else if t.match(r-if) != none {
      let (cond, w) = _widths(t.match(r-if).captures.first().trim())
      let has-else = next != none and next.text.match(r-else) != none
      nodes.push((kind: "if", text: cond, widths: w, then: body,
        otherwise: if has-else { _parse(next.children, kw) } else { () }))
      i += if has-else { 2 } else { 1 }
    } else if t.match(r-repeat) != none and next != none and next.text.match(r-until) != none and not next.text.ends-with(":") {
      nodes.push((kind: "until", text: next.text.match(r-until).captures.first().trim(), body: body))
      i += 2
    } else if t.match(r-for) != none {
      nodes.push((kind: "for", text: t.match(r-for).captures.first().trim(), body: body))
      i += 1
    } else if t.match(r-while) != none {
      nodes.push((kind: "while", text: t.match(r-while).captures.first().trim(), body: body))
      i += 1
    } else if t.match(r-func) != none {
      let c = t.match(r-func).captures
      nodes.push((kind: "function", text: c.at(0),
        params: c.at(1).split(",").map(p => p.trim()).filter(p => p != ""), body: body))
      i += 1
    } else if t.match(r-switch) != none {
      let (expr, w) = _widths(t.match(r-switch).captures.first().trim())
      let cases = ()
      let default = none
      if b.children.len() > 0 {
        let cbase = calc.min(..b.children.map(l => l.indent))
        for cb in _group(b.children, cbase) {
          let cm = cb.text.match(r-case)
          if cm != none {
            let label = _strip-colon(cm.captures.first().trim())
            let q = label.match(regex("^\"(.*)\"$"))
            cases.push((label: if q == none { label } else { q.captures.first() }, body: _parse(cb.children, kw)))
          } else if cb.text.match(r-else) != none {
            default = (label: k.at("default"), body: _parse(cb.children, kw))
          }
        }
      }
      nodes.push((kind: "switch", text: expr, widths: w, cases: cases, default: default))
      i += 1
    } else if t.match(r-input) != none {
      nodes.push((kind: "input", text: _io-text(t.match(r-input).captures.first())))
      i += 1
    } else if t.match(r-output) != none {
      nodes.push((kind: "output", text: _io-text(t.match(r-output).captures.first())))
      i += 1
    } else {
      nodes.push((kind: "task", text: t))
      i += 1
    }
  }
  nodes
}

// ---------------------------------------------------------------------------
// StruktoLab JSON trees (the `model` of a .struktolab file)

#let _from-tree(node) = {
  if node == none { return () }
  let t = node.at("type", default: none)
  if t == "InsertNode" or t == "Placeholder" or t == none {
    return if t == "InsertNode" { _from-tree(node.at("followElement", default: none)) } else { () }
  }
  let follow = _from-tree(node.at("followElement", default: none))
  let txt = node.at("text", default: "")
  let me = if t == "TaskNode" { (kind: "task", text: txt) } else if t == "InputNode" { (kind: "input", text: txt) } else if t == "OutputNode" {
    (kind: "output", text: txt)
  } else if t == "HeadLoopNode" { (kind: "while", text: txt, body: _from-tree(node.at("child", default: none))) } else if t == "CountLoopNode" {
    (kind: "for", text: txt, body: _from-tree(node.at("child", default: none)))
  } else if t == "FootLoopNode" { (kind: "until", text: txt, body: _from-tree(node.at("child", default: none))) } else if t == "BranchNode" {
    (kind: "if", text: txt, widths: node.at("columnWidths", default: none),
      then: _from-tree(node.at("trueChild", default: none)), otherwise: _from-tree(node.at("falseChild", default: none)))
  } else if t == "CaseNode" {
    let d = node.at("defaultNode", default: none)
    (kind: "switch", text: txt, widths: node.at("columnWidths", default: none),
      cases: node.at("cases", default: ()).map(c => (label: c.at("text", default: ""), body: _from-tree(c.at("followElement", default: none)))),
      default: if node.at("defaultOn", default: false) and d != none {
        (label: d.at("text", default: "Sonst"), body: _from-tree(d.at("followElement", default: none)))
      } else { none })
  } else if t == "FunctionNode" {
    (kind: "function", text: txt, params: node.at("parameters", default: ()).map(p => p.at("parName", default: "")),
      body: _from-tree(node.at("child", default: none)))
  } else if t == "TryCatchNode" {
    (kind: "try", body: _from-tree(node.at("tryChild", default: none)), catch-text: txt,
      catch-body: _from-tree(node.at("catchChild", default: none)))
  } else { (kind: "task", text: txt) }
  (me,) + follow
}

// ---------------------------------------------------------------------------
// Rendering. Every element draws its top edge only; the surrounding container
// draws the rest, so stretched columns get no stray lines.

#let _render-node(n, cfg) = {
  let s = cfg.stroke
  let pad = (x: 0.55em, y: 0.4em)
  let ind = cfg.indent
  let c = cfg.colors.at(_group-of(n.kind))
  let last-color(seq) = if seq.len() == 0 { cfg.colors.task } else { cfg.colors.at(_group-of(seq.last().kind)) }
  // Vertical dividers are columns of the stroke's width, filled with its paint:
  // they always span the full row and no filled content can cover them.
  let st = stroke(s)
  let th = if st.thickness == auto { 1pt } else { st.thickness }
  let paint = if st.paint == auto { black } else { st.paint }
  let bar = grid.cell(fill: paint, [])
  let seq(items) = if items.len() == 0 { block(width: 100%, height: 1.2em, stroke: (top: s)) } else {
    stack(..items.map(m => _render-node(m, cfg)))
  }
  let row(body, fill: c, mittig: false) = block(width: 100%, inset: pad, fill: fill, if mittig { align(center, body) } else { body })
  let indented(body-items) = grid(
    columns: (ind, th, 1fr),
    grid.cell(fill: c, []),
    bar,
    grid.cell(fill: last-color(body-items), seq(body-items)),
  )
  // a row whose top edge starts at the indent (loop footer, closing brace)
  let footer(body) = block(width: 100%, fill: c, {
    place(top + left, dx: ind, line(length: 100% - ind, stroke: s))
    block(width: 100%, inset: pad, body)
  })
  let frac(ws, n) = if ws != none and ws.len() == n { ws } else { (1 / n,) * n }

  block(width: 100%, stroke: (top: s), fill: c, breakable: false, {
    if n.kind == "task" { row(n.text) } else if n.kind == "input" { row[▶ #n.text] } else if n.kind == "output" {
      row[◀ #n.text]
    } else if n.kind in ("while", "for") {
      row(n.text)
      indented(n.body)
    } else if n.kind == "until" {
      indented(n.body)
      footer(n.text)
    } else if n.kind == "function" {
      row(n.text + "(" + n.params.join(", ") + ") {")
      indented(n.body)
      footer("}")
    } else if n.kind == "try" {
      row("Try")
      indented(n.body)
      block(width: 100%, stroke: (top: s), row("Catch" + if n.catch-text != "" { " (" + n.catch-text + ")" } else { "" }))
      indented(n.catch-body)
    } else if n.kind == "if" {
      let (w1, w2) = frac(n.widths, 2)
      let r1 = w1 / (w1 + w2) * 100%
      row(n.text, mittig: true)
      block(width: 100%, height: cfg.slope, {
        place(line(start: (0%, 0%), end: (r1, 100%), stroke: s))
        place(line(start: (100%, 0%), end: (r1, 100%), stroke: s))
      })
      grid(
        columns: (w1 * 1fr, th, w2 * 1fr),
        grid.cell(inset: (x: pad.x, y: 0.25em), align(left, text(size: 0.8em, cfg.kw.at("true")))),
        bar,
        grid.cell(inset: (x: pad.x, y: 0.25em), align(right, text(size: 0.8em, cfg.kw.at("false")))),
        grid.cell(fill: last-color(n.then), seq(n.then)),
        bar,
        grid.cell(fill: last-color(n.otherwise), seq(n.otherwise)),
      )
    } else if n.kind == "switch" {
      let cols = n.cases + if n.default != none { (n.default,) } else { () }
      let k = cols.len()
      let ws = frac(n.widths, k)
      let total = ws.sum()
      let cum = (0.0,)
      for w in ws { cum.push(cum.last() + w / total) }
      row(n.text, mittig: true)
      block(width: 100%, height: cfg.slope, {
        if n.default != none {
          let fl = cum.at(k - 1)
          place(line(start: (0%, 0%), end: (fl * 100%, 100%), stroke: s))
          place(line(start: (100%, 0%), end: (fl * 100%, 100%), stroke: s))
          for i in range(1, k - 1) {
            place(line(start: (cum.at(i) * 100%, cum.at(i) / fl * 100%), end: (cum.at(i) * 100%, 100%), stroke: s))
          }
        } else {
          place(line(start: (0%, 0%), end: (100%, 100%), stroke: s))
          for i in range(1, k) {
            place(line(start: (cum.at(i) * 100%, cum.at(i) * 100%), end: (cum.at(i) * 100%, 100%), stroke: s))
          }
        }
      })
      grid(
        columns: ws.map(w => (w * 1fr, th)).flatten().slice(0, 2 * k - 1),
        ..cols.enumerate().map(((i, col)) => {
          let cell = grid.cell(
            fill: last-color(col.body),
            stack(block(width: 100%, inset: pad, fill: c, col.label), seq(col.body)),
          )
          if i < k - 1 { (cell, bar) } else { (cell,) }
        }).flatten(),
      )
    }
  })
}

/// A structogram (Nassi-Shneiderman diagram) from StruktoLab pseudocode or a
/// StruktoLab file. The pseudocode is indentation-based, with German or
/// English keywords:
///
/// ```example
/// #structogram(```
/// eingabe("Zahl n")
/// ergebnis = 1
/// wiederhole für i = 1 bis n:
///     ergebnis = ergebnis * i
/// falls ergebnis > 100:
///     ausgabe("groß")
/// sonst:
///     ausgabe(ergebnis)
/// ```, width: 9cm)
/// ```
///
/// Statements: plain lines, `eingabe(…)`/`input(…)`, `ausgabe(…)`/`output(…)`;
/// blocks: `falls …:`/`sonst:`, `unterscheide …:` with `fall …:` and `sonst:`,
/// `wiederhole solange …:`, `wiederhole für …:`, `wiederhole:` … `solange …`,
/// `funktion name(a, b):`, `versuche:`/`fange …:`. Column widths go in brackets
/// after a condition: `falls x > 0 [0.7, 0.3]:`.
///
/// -> content
#let structogram(
  /// Pseudocode (string or raw block), a StruktoLab tree, or a `.struktolab`
  /// document (`json("algo.struktolab")`).
  /// -> string | content | dictionary
  source,
  /// Keyword language of the pseudocode and the Wahr/Falsch labels:
  /// `"de"`, `"en"` or `auto` (the document language, else German; a
  /// `.struktolab` document brings its own).
  /// -> string | auto
  lang: auto,
  /// Width of the diagram.
  /// -> length | relative
  width: 100%,
  /// Colours like StruktoLab: `"color"`, `"greyscale"` or `"bw"`.
  /// -> string
  color-mode: "color",
  /// Font size.
  /// -> length
  size: 10pt,
  /// Line stroke.
  /// -> stroke
  stroke: 0.8pt + rgb("#333333"),
) = context {
  let doc-lang = if type(source) == dictionary and "settings" in source { source.settings.at("lang", default: none) } else { none }
  let l = if lang != auto { lang } else if doc-lang != none { doc-lang } else if text.lang in ("de", "en") { text.lang } else { "de" }
  assert(l in _keywords, message: "lang must be \"de\" or \"en\"")
  assert(color-mode in _colors, message: "color-mode must be \"color\", \"greyscale\" or \"bw\"")
  let kw = _keywords.at(l)
  let nodes = if type(source) == dictionary {
    _from-tree(if "model" in source { source.model } else { source })
  } else {
    _parse(_tokenize(if type(source) == str { source } else { source.text }), kw)
  }
  let cfg = (stroke: stroke, colors: _colors.at(color-mode), kw: kw, indent: 1.45em, slope: 1.3em + 0.4em)
  set text(size: size)
  set par(justify: false)
  block(width: width, stroke: (left: stroke, right: stroke, bottom: stroke), breakable: false, {
    set block(spacing: 0pt)
    if nodes.len() == 0 { block(width: 100%, height: 1.6em, stroke: (top: stroke)) } else {
      stack(..nodes.map(n => _render-node(n, cfg)))
    }
  })
}
