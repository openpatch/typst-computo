// Drawings for computer science lessons, built with CeTZ.

#import "@preview/cetz:0.5.2"
#import "labels.typ": label

#let _accent = rgb("#eb811b")
#let _grey = rgb("#68778d")

/// A singly linked list: one box per node, arrows to the next node and
/// `null` at the end. Named references (`head`, `tail`, `aktuell`, …) point
/// from above. An empty list shows each reference pointing to `null`.
///
/// ```example
/// #linked-list(("Anna", "Ben", "Cem"), pointers: (head: 0, tail: 2), highlight: 2)
/// ```
///
/// -> content
#let linked-list(
  /// Contents of the nodes, front to back.
  /// -> array
  items,
  /// References as `(name: index)`; for an empty list the indices are ignored.
  /// -> dictionary
  pointers: (:),
  /// Draw the `null` at the end of the list.
  /// -> bool
  null-end: true,
  /// Index (or array of indices) of highlighted nodes.
  /// -> int | array | none
  highlight: none,
  /// Fill of highlighted nodes.
  /// -> color
  highlight-fill: _accent.lighten(70%),
  /// Horizontal gap between two nodes (canvas units = em).
  /// -> float
  gap: 1.2,
  /// Font size.
  /// -> length
  size: 10pt,
) = context {
  let marked = if highlight == none { () } else if type(highlight) == array { highlight } else { (highlight,) }
  let null-label = text(fill: _grey, label("null"))
  let ref(name) = if type(name) == str { raw(name) } else { name }
  set text(size: size)
  cetz.canvas(length: 1em, {
    import cetz.draw: rect, line, circle, content, group, set-origin, anchor
    let arrow = (end: "straight")
    if items.len() == 0 {
      for (i, name) in pointers.keys().enumerate() {
        let x = i * (3 + gap)
        content((x, 2.2), ref(name), name: "p" + str(i))
        content((x, 0), null-label, name: "n" + str(i))
        line("p" + str(i) + ".south", "n" + str(i) + ".north", mark: arrow)
      }
    } else {
    for (i, item) in items.enumerate() {
      let pos = if i == 0 { (0, 0) } else { (rel: (gap, 0), to: "k" + str(i - 1) + ".east") }
      content(
        pos,
        box(
          inset: 0.45em,
          radius: 2pt,
          stroke: 1pt,
          fill: if i in marked { highlight-fill } else { white },
          item,
        ),
        anchor: if i == 0 { "center" } else { "west" },
        name: "k" + str(i),
      )
      if i > 0 { line("k" + str(i - 1) + ".east", "k" + str(i) + ".west", mark: arrow) }
    }
    let last = "k" + str(items.len() - 1)
    if null-end {
      content((rel: (gap, 0), to: last + ".east"), null-label, anchor: "west", name: "null")
      line(last + ".east", "null.west", mark: arrow)
    }
    // references pointing to the same node are listed together
    let groups = (:)
    for (name, i) in pointers {
      groups.insert(str(i), groups.at(str(i), default: ()) + (ref(name),))
    }
    for (i, names) in groups {
      let k = "k" + i
      content((rel: (0, 2.2), to: k + ".north"), names.join([, ]), anchor: "south", name: "p" + i)
      line("p" + i + ".south", k + ".north", mark: arrow)
    }
    }
  })
}

// ---------------------------------------------------------------------------
// Flowcharts (program flow charts) in the symbols used at school.

/// Flowchart node: start/end (rounded rectangle).
#let fc-terminal(body) = (kind: "terminal", body: body)
/// Flowchart node: an instruction (rectangle).
#let fc-process(body) = (kind: "process", body: body)
/// Flowchart node: input/output or loop header (parallelogram).
#let fc-io(body) = (kind: "io", body: body)
/// Flowchart node: a condition (diamond).
#let fc-decision(body) = (kind: "decision", body: body)
/// Flowchart node without text, for students to label.
#let fc-blank(kind: "process") = (kind: kind, body: none)

#let _fc-shape(kind, y, w, hh, stroke) = {
  import cetz.draw: rect, line, circle, content, group, set-origin, anchor
  if kind == "terminal" {
    rect((-w, y - hh), (w, y + hh), radius: hh * 0.95, stroke: stroke)
  } else if kind == "io" {
    let s = 0.3
    line((-w + s, y + hh), (w, y + hh), (w - s, y - hh), (-w, y - hh), close: true, stroke: stroke)
  } else if kind == "decision" {
    line((0, y + hh), (w, y), (0, y - hh), (-w, y), close: true, stroke: stroke)
  } else {
    rect((-w, y - hh), (w, y + hh), stroke: stroke)
  }
}

/// A flowchart laid out top to bottom. Two optional edges run around the
/// outside: the jump back to a loop header (`loop`, left) and the exit of
/// the loop (`exit`, right, labelled "fertig"/"done").
///
/// ```example
/// #flowchart(
///   (fc-terminal[Start], fc-io[wiederhole 4-mal], fc-process[gehe 50 vor],
///    fc-process[drehe 90° nach links], fc-terminal[Ende]),
///   loop: (from: 3, to: 1),
///   exit: (from: 1, to: 4),
/// )
/// ```
///
/// -> content
#let flowchart(
  /// Nodes from top to bottom, made with `fc-terminal`, `fc-process`,
  /// `fc-io`, `fc-decision` or `fc-blank`.
  /// -> array
  nodes,
  /// Jump back `(from: index, to: index)`, drawn on the left.
  /// -> dictionary | none
  loop: none,
  /// Loop exit `(from: index, to: index)`, drawn on the right.
  /// -> dictionary | none
  exit: none,
  /// Label of the exit edge; `auto` uses the document language.
  /// -> content | auto
  exit-label: auto,
  /// Node width in cm.
  /// -> float
  width: 4.4,
  /// Node height in cm (decisions are 1.7 times as high).
  /// -> float
  height: 0.72,
  /// Vertical gap between nodes in cm.
  /// -> float
  gap: 0.42,
  /// Font size.
  /// -> length
  size: 8.5pt,
  /// Line stroke.
  /// -> stroke
  stroke: 0.6pt,
) = context {
  let exit-label = if exit-label == auto { label("done") } else { exit-label }
  let w = width / 2
  let hs = nodes.map(k => if k.kind == "decision" { height * 1.7 } else { height })
  let ys = ()
  let cur = 0.0
  for h in hs {
    ys.push(cur - h / 2)
    cur = cur - h - gap
  }
  cetz.canvas(length: 1cm, {
    import cetz.draw: rect, line, circle, content, group, set-origin, anchor
    let arrow(..pts) = line(..pts, stroke: stroke, mark: (end: ">", scale: 0.45, fill: black))
    for (i, k) in nodes.enumerate() {
      _fc-shape(k.kind, ys.at(i), w, hs.at(i) / 2, stroke)
      if k.body != none { content((0, ys.at(i)), text(size: size, k.body)) }
    }
    for i in range(nodes.len() - 1) {
      if loop != none and loop.from == i { continue }
      arrow((0, ys.at(i) - hs.at(i) / 2), (0, ys.at(i + 1) + hs.at(i + 1) / 2))
    }
    if loop != none {
      let (a, b) = (ys.at(loop.from), ys.at(loop.to))
      let x = -w - 0.7
      arrow((-w, a), (x, a), (x, b), (-w, b))
    }
    if exit != none {
      let (a, b) = (ys.at(exit.from), ys.at(exit.to))
      let x = w + 0.7
      arrow((w, a), (x, a), (x, b), (w, b))
      content((x + 0.02, a - 0.3), text(size: 0.82 * size, exit-label), anchor: "west", padding: 0.05)
    }
  })
}

/// A single flowchart symbol without text, e.g. for a symbol legend.
///
/// ```example
/// #flowchart-symbol("decision")
/// ```
///
/// -> content
#let flowchart-symbol(kind, width: 1.8, height: 0.52, stroke: 0.6pt) = cetz.canvas(length: 1cm, {
  _fc-shape(kind, 0, width / 2, height / 2, stroke)
})

// ---------------------------------------------------------------------------

/// The coordinate grid of a turtle program (Python `turtle`, Scratch): the
/// origin in the middle, one cell = `step` turtle pixels. Dots and a pen
/// path can be drawn in turtle coordinates, e.g. for a model solution.
///
/// ```example
/// #turtle-grid(
///   dots: range(5).map(i => (-160 + 80 * i, 0, if calc.even(i) { 30 } else { 10 })),
///   path: ((0, 0), (80, 0), (80, 80)),
/// )
/// ```
///
/// -> content
#let turtle-grid(
  /// Half the width of the grid in turtle pixels.
  /// -> int
  extent: 200,
  /// Turtle pixels per cell.
  /// -> int
  step: 40,
  /// Side length of a cell on paper.
  /// -> length
  cell: 0.6cm,
  /// Axis labels every `label-step` turtle pixels; `none` hides them.
  /// -> int | none
  label-step: 80,
  /// Dots `(x, y, diameter)` in turtle pixels.
  /// -> array
  dots: (),
  /// Polyline of the pen in turtle pixels.
  /// -> array
  path: (),
  /// Colour of dots and path.
  /// -> color
  color: rgb("#b3261e"),
  /// Turtle `(x, y, heading)` with heading in degrees (0 = east), or `none`.
  /// -> array | none
  turtle: (0, 0, 0),
) = cetz.canvas(length: cell, {
  import cetz.draw: rect, line, circle, content, group, set-origin, anchor
  let s = 1 / step
  let n = calc.quo(extent, step)
  for i in range(-n, n + 1) {
    let st = if i == 0 { 0.7pt + luma(110) } else { 0.4pt + luma(190) }
    line((i, -n), (i, n), stroke: st)
    line((-n, i), (n, i), stroke: st)
  }
  if label-step != none {
    for v in range(-extent, extent + 1, step: label-step) {
      content((v * s, -n - 0.35), text(size: 6pt, fill: luma(110), str(v)))
      content((-n - 0.5, v * s), text(size: 6pt, fill: luma(110), str(v)))
    }
  }
  if path.len() > 1 {
    line(..path.map(p => (p.first() * s, p.last() * s)), stroke: 1.2pt + color)
  }
  for d in dots {
    circle((d.at(0) * s, d.at(1) * s), radius: d.at(2) / 2 * s, fill: color, stroke: none)
  }
  if turtle != none {
    let (x, y, h) = turtle
    let r(dx, dy) = (x * s + dx * calc.cos(h * 1deg) - dy * calc.sin(h * 1deg),
      y * s + dx * calc.sin(h * 1deg) + dy * calc.cos(h * 1deg))
    line(r(-0.09, -0.14), r(0.18, 0), r(-0.09, 0.14), close: true, fill: luma(50), stroke: none)
  }
})

/// A chain of boxes connected by arrows — the IPO model (input, processing,
/// output, storage; German EVA).
///
/// ```example
/// #ipo-chain(([Eingabe], [Tasten: 3 + 4]), ([Verarbeitung], [rechnen]), ([Ausgabe], [Display: 7]))
/// ```
///
/// -> content
#let ipo-chain(
  /// Box width in cm.
  /// -> float
  width: 4,
  /// Box height in cm.
  /// -> float
  height: 2,
  /// Gap between boxes in cm.
  /// -> float
  gap: 1,
  /// Frame colours, used in turn.
  /// -> array
  colors: (rgb("#23373b"), _accent, rgb("#23373b"), rgb("#14b03d")),
  /// Stages as `(heading, body)`.
  ..stages,
) = cetz.canvas(length: 1cm, {
  import cetz.draw: rect, line, circle, content, group, set-origin, anchor
  for (i, (head, body)) in stages.pos().enumerate() {
    let x = i * (width + gap)
    let c = colors.at(calc.rem(i, colors.len()))
    rect((x, 0), (x + width, height), radius: 0.15, stroke: 1.5pt + c)
    content((x + width / 2, height - 0.4), text(weight: "bold", fill: c, head))
    content((x + width / 2, (height - 0.8) / 2), box(width: (width - 0.3) * 1cm, align(center, text(size: 0.85em, body))))
    if i > 0 {
      line((x - gap + 0.12, height / 2), (x - 0.12, height / 2), stroke: 1.5pt, mark: (end: ">", fill: black))
    }
  }
})
