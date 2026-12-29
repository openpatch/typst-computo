// Graphs and finite automata (DFA/NFA). Both are drawn from named nodes with
// given positions; edges end at the node border, opposite edges are bent,
// loops sit above the node.

#import "@preview/cetz:0.5.2"

#let _accent = rgb("#eb811b")
#let _accent-light = rgb("#fdeedd")

#let _sub(a, b) = (a.at(0) - b.at(0), a.at(1) - b.at(1))
#let _add(a, b) = (a.at(0) + b.at(0), a.at(1) + b.at(1))
#let _mul(a, k) = (a.at(0) * k, a.at(1) * k)
#let _len(a) = calc.sqrt(calc.pow(a.at(0), 2) + calc.pow(a.at(1), 2))
#let _unit(a) = _mul(a, 1 / _len(a))
#let _rot(a, ang) = (a.at(0) * calc.cos(ang) - a.at(1) * calc.sin(ang), a.at(0) * calc.sin(ang) + a.at(1) * calc.cos(ang))

#let _edge-label(body, size) = box(fill: white, inset: 1.5pt, text(size: size, [#body]))

// Draws one edge between two circles (centres p, q, radius r). `bend` > 0
// curves the edge to its left; `loop` draws a loop above p.
#let _edge(p, q, r, label: none, directed: true, bend: 0, stroke: 0.8pt, size: 8pt, loop-dir: 90deg) = {
  import cetz.draw: line, bezier, content
  let mark = if directed { (end: "straight") } else { (:) }
  if p == q {
    let u = (calc.cos(loop-dir), calc.sin(loop-dir))
    let a = _add(p, _mul(_rot(u, 25deg), r))
    let b = _add(p, _mul(_rot(u, -25deg), r))
    let c1 = _add(p, _mul(_rot(u, 30deg), r * 2.6))
    let c2 = _add(p, _mul(_rot(u, -30deg), r * 2.6))
    bezier(a, b, c1, c2, stroke: stroke, mark: mark)
    if label != none {
      content(_add(p, _mul(u, r * 2.35)), _edge-label(label, size), anchor: if loop-dir == 90deg { "south" } else { "center" })
    }
  } else if bend == 0 {
    let d = _unit(_sub(q, p))
    let a = _add(p, _mul(d, r))
    let b = _sub(q, _mul(d, r))
    line(a, b, stroke: stroke, mark: mark)
    if label != none { content(_mul(_add(a, b), 0.5), _edge-label(label, size)) }
  } else {
    let d = _unit(_sub(q, p))
    let n = _rot(d, 90deg)
    let a = _add(p, _mul(_rot(d, 25deg), r))
    let b = _add(q, _mul(_rot(_mul(d, -1), -25deg), r))
    let m = _add(_mul(_add(p, q), 0.5), _mul(n, bend))
    let ctrl = _add(_mul(_add(a, b), 0.5), _mul(n, bend * 1.33))
    bezier(a, b, ctrl, stroke: stroke, mark: mark)
    if label != none { content(m, _edge-label(label, size)) }
  }
}

// Distance of point c from the segment a–b.
#let _seg-dist(a, b, c) = {
  let ab = _sub(b, a)
  let l2 = calc.pow(ab.at(0), 2) + calc.pow(ab.at(1), 2)
  let u = if l2 == 0 { 0 } else { calc.clamp(((c.at(0) - a.at(0)) * ab.at(0) + (c.at(1) - a.at(1)) * ab.at(1)) / l2, 0, 1) }
  _len(_sub(c, _add(a, _mul(ab, u))))
}

// Bend of an edge: an explicit value from `bends` ("from->to"), otherwise
// bent when the opposite edge exists or when the straight line would pass
// through another node.
#let _bend-of(e, positions, r, bends, opposite) = {
  let key = e.from + "->" + e.to
  if key in bends { return bends.at(key) }
  if e.from == e.to { return 0 }
  let p = positions.at(e.from)
  let q = positions.at(e.to)
  let blocked = positions.pairs().any(((n, c)) => n != e.from and n != e.to and _seg-dist(p, q, c) < r * 1.4)
  if blocked { 1.1 } else if opposite { 0.3 } else { 0 }
}

#let _edges-norm(edges, known: none, what: "node") = edges.map(e => {
  if known != none {
    for n in (e.at(0), e.at(1)) {
      assert(n in known, message: "unknown " + what + ": " + str(n))
    }
  }
  (from: e.at(0), to: e.at(1), label: if e.len() > 2 { e.at(2) } else { none })
})

/// A graph from named nodes with positions (in cm) and edges
/// `(from, to)` or `(from, to, weight)`. Directed graphs draw arrows; two
/// opposite directed edges are bent apart.
///
/// ```example
/// #graph-diagram(
///   (A: (0, 0), B: (2.5, 0.8), C: (2.5, -1), D: (5, 0)),
///   (("A", "B", 4), ("A", "C", 2), ("B", "D", 5), ("C", "D", 8), ("B", "C", 1)),
///   highlight-edges: (("A", "C"), ("C", "B"), ("B", "D")),
/// )
/// ```
///
/// -> content
#let graph-diagram(
  /// Node names with positions in cm, e.g. `(A: (0, 0), B: (2, 1))`.
  /// -> dictionary
  nodes,
  /// Edges `(from, to)` or `(from, to, weight)`.
  /// -> array
  edges,
  /// Draw arrows.
  /// -> bool
  directed: false,
  /// Nodes to highlight.
  /// -> array
  highlight-nodes: (),
  /// Edges to highlight, as `(from, to)` (either direction for undirected graphs).
  /// -> array
  highlight-edges: (),
  /// Colour of highlighted edges and node fill.
  /// -> color
  highlight-color: _accent,
  /// Node diameter in cm.
  /// -> float
  node-size: 0.75,
  /// Font size of node names.
  /// -> length
  size: 9pt,
  /// Font size of weights.
  /// -> length
  label-size: 8pt,
  /// Bends per edge in cm, e.g. `("A->D": 1.2)`; negative bends to the right.
  /// -> dictionary
  bend: (:),
) = {
  let es = _edges-norm(edges, known: nodes.keys())
  let r = node-size / 2
  let hl(e) = highlight-edges.any(h => (h.at(0) == e.from and h.at(1) == e.to)
    or (not directed and h.at(0) == e.to and h.at(1) == e.from))
  cetz.canvas(length: 1cm, {
    import cetz.draw: circle, content
    for e in es {
      let reverse = directed and es.any(f => f.from == e.to and f.to == e.from) and e.from != e.to
      _edge(nodes.at(e.from), nodes.at(e.to), r, label: e.label, directed: directed,
        bend: _bend-of(e, nodes, r, bend, reverse),
        stroke: if hl(e) { 2pt + highlight-color } else { 0.8pt }, size: label-size)
    }
    for (name, p) in nodes {
      circle(p, radius: r, stroke: 0.8pt,
        fill: if name in highlight-nodes { highlight-color.lighten(70%) } else { white })
      content(p, text(size: size, name))
    }
  })
}

/// The adjacency matrix of a graph; weights for weighted graphs, otherwise
/// 1. Missing edges show `empty` ("–" by default; use `0` or `$infinity$`).
///
/// ```example
/// #adjacency-matrix(("A", "B", "C"), (("A", "B", 4), ("B", "C", 1)))
/// ```
///
/// -> content
#let adjacency-matrix(
  /// Node names in order, or the node dictionary of `graph-diagram`.
  /// -> array | dictionary
  nodes,
  /// Edges `(from, to)` or `(from, to, weight)`.
  /// -> array
  edges,
  /// Directed graph (otherwise the matrix is symmetric).
  /// -> bool
  directed: false,
  /// Entry for a missing edge.
  /// -> content | string | int
  empty: "–",
  /// Cell width.
  /// -> length
  cell: 1cm,
  /// Font size.
  /// -> length
  size: 9pt,
) = {
  let names = if type(nodes) == dictionary { nodes.keys() } else { nodes }
  let es = _edges-norm(edges)
  let entry(a, b) = {
    let e = es.find(e => (e.from == a and e.to == b) or (not directed and e.from == b and e.to == a))
    if e == none { [#empty] } else if e.label == none { [1] } else { [#e.label] }
  }
  table(
    columns: (cell,) * (names.len() + 1),
    align: center + horizon,
    fill: (x, y) => if x == 0 or y == 0 { luma(235) },
    [], ..names.map(n => text(size: size, weight: "bold", n)),
    ..names.map(a => (text(size: size, weight: "bold", a), ..names.map(b => text(size: size, entry(a, b))))).flatten(),
  )
}

// ---------------------------------------------------------------------------

/// A finite automaton (DFA/NFA): states with positions (in cm), transitions
/// `(from, to, label)`, a start state (incoming arrow) and accepting states
/// (double circle). Several symbols share one label, e.g. `"a, b"`; use `"ε"`
/// for empty transitions. The same arguments work for `automaton-table`.
///
/// ```example
/// #automaton(
///   states: (q0: (0, 0), q1: (2.5, 0), q2: (5, 0)),
///   transitions: (("q0", "q0", "b"), ("q0", "q1", "a"), ("q1", "q2", "b"),
///                 ("q2", "q1", "a"), ("q1", "q1", "a"), ("q2", "q0", "b")),
///   start: "q0",
///   accept: ("q2",),
/// )
/// ```
///
/// -> content
#let automaton(
  /// State names with positions in cm.
  /// -> dictionary
  states: (:),
  /// Transitions `(from, to, label)`.
  /// -> array
  transitions: (),
  /// Start state.
  /// -> string
  start: none,
  /// Accepting states.
  /// -> array
  accept: (),
  /// Direction of the start arrow.
  /// -> angle
  start-dir: 180deg,
  /// Direction of loops per state, e.g. `(q2: -90deg)`; default above.
  /// -> dictionary
  loops: (:),
  /// States to highlight (e.g. the current state of a run).
  /// -> array
  highlight: (),
  /// Fill of highlighted states.
  /// -> color
  highlight-fill: _accent-light,
  /// Bends per transition in cm, e.g. `("q2->q0": 1.4)`; negative bends to
  /// the right. Transitions that would cross a state are bent automatically.
  /// -> dictionary
  bend: (:),
  /// State diameter in cm.
  /// -> float
  node-size: 0.85,
  /// Font size of state names.
  /// -> length
  size: 9pt,
  /// Font size of transition labels.
  /// -> length
  label-size: 8pt,
) = cetz.canvas(length: 1cm, {
  import cetz.draw: circle, content, line
  let r = node-size / 2
  let es = _edges-norm(transitions, known: states.keys(), what: "state")
  assert(start == none or start in states, message: "unknown start state: " + str(start))
  // transitions between the same two states are merged into one label
  let merged = ()
  for e in es {
    let i = merged.position(m => m.from == e.from and m.to == e.to)
    if i == none { merged.push(e) } else { merged.at(i).label = [#merged.at(i).label, #e.label] }
  }
  for e in merged {
    let reverse = merged.any(f => f.from == e.to and f.to == e.from) and e.from != e.to
    _edge(states.at(e.from), states.at(e.to), r, label: e.label, directed: true,
      bend: _bend-of(e, states, r, bend, reverse), size: label-size,
      loop-dir: loops.at(e.from, default: 90deg))
  }
  for (name, p) in states {
    circle(p, radius: r, stroke: 0.8pt, fill: if name in highlight { highlight-fill } else { white })
    if name in accept { circle(p, radius: r - 0.07, stroke: 0.8pt) }
    content(p, text(size: size, name))
  }
  if start != none {
    let p = states.at(start)
    let u = (calc.cos(start-dir), calc.sin(start-dir))
    line(_add(p, _mul(u, r + 0.6)), _add(p, _mul(u, r)), stroke: 0.8pt, mark: (end: "straight"))
  }
})

/// The transition table of a finite automaton, from the same arguments as
/// `automaton`. The start state is marked with →, accepting states with *.
/// For a DFA each cell holds one state; for an NFA a set (∅ if empty).
///
/// ```example
/// #automaton-table(
///   states: (q0: (0, 0), q1: (2, 0)),
///   transitions: (("q0", "q1", "a"), ("q1", "q1", "a, b"), ("q0", "q0", "b")),
///   start: "q0", accept: ("q1",),
/// )
/// ```
///
/// -> content
#let automaton-table(
  states: (:),
  transitions: (),
  start: none,
  accept: (),
  /// Input symbols in column order; `auto` collects them from the labels.
  /// -> array | auto
  alphabet: auto,
  /// Force set notation (NFA) even if every cell has at most one state.
  /// -> bool | auto
  sets: auto,
  /// Font size.
  /// -> length
  size: 9pt,
  ..ignored,
) = {
  let names = if type(states) == dictionary { states.keys() } else { states }
  let es = _edges-norm(transitions).map(e => e + (symbols: if type(e.label) == str {
    e.label.split(",").map(s => s.trim()).filter(s => s != "")
  } else { (e.label,) }))
  let sigma = if alphabet != auto { alphabet } else {
    let all = es.map(e => e.symbols).flatten().dedup()
    all.filter(s => s != "ε").sorted() + all.filter(s => s == "ε")
  }
  let targets(q, a) = es.filter(e => e.from == q and a in e.symbols).map(e => e.to).dedup()
  let nfa = if sets != auto { sets } else { names.any(q => sigma.any(a => targets(q, a).len() != 1)) }
  let cell(q, a) = {
    let ts = targets(q, a)
    if nfa { if ts.len() == 0 { $emptyset$ } else { "{" + ts.join(", ") + "}" } } else { ts.at(0, default: "–") }
  }
  table(
    columns: sigma.len() + 1,
    align: center + horizon,
    inset: 6pt,
    fill: (x, y) => if x == 0 or y == 0 { luma(235) },
    text(size: size)[], ..sigma.map(a => text(size: size, weight: "bold", a)),
    ..names.map(q => (
      text(size: size, weight: "bold", (if q == start { "→ " } else { "" }) + (if q in accept { "*" } else { "" }) + q),
      ..sigma.map(a => text(size: size, cell(q, a))),
    )).flatten(),
  )
}
