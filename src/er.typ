// Entity-relationship diagrams in Chen notation, as used in German schools:
// entities as rectangles, relationships as diamonds, attributes as ellipses
// (key attributes underlined), cardinalities such as 1, n, m on the lines.
// All functions are CeTZ draw commands; place them on one `cetz.canvas`.
// Lines are drawn below the white shapes, so they end at their borders.

#import "@preview/cetz:0.5.2"

#let _text(body, size) = text(size: size, body)

/// CeTZ: an entity (rectangle; double frame for a weak entity).
///
/// ```example
/// #cetz.canvas({
///   er-entity((0, 0), "kunde", [Kunde])
///   er-relationship((3.5, 0), "bestellt", [bestellt])
///   er-entity((7, 0), "artikel", [Artikel])
///   er-attribute((-1, 1.4), "knr", [KNr], of: "kunde", key: true)
///   er-attribute((1, 1.4), "kname", [Name], of: "kunde")
///   er-attribute((3.5, 1.4), "datum", [Datum], of: "bestellt")
///   er-attribute((7, 1.4), "anr", [ANr], of: "artikel", key: true)
///   er-link("kunde", "bestellt", cardinality: "n")
///   er-link("bestellt", "artikel", cardinality: "m")
/// })
/// ```
#let er-entity(
  /// Centre.
  pos,
  /// Name for links and attributes.
  /// -> string
  name,
  /// Label.
  /// -> content | string
  body,
  /// Weak entity (double frame).
  /// -> bool
  weak: false,
  /// Size `(width, height)` in canvas units.
  /// -> array
  size: (2.4, 0.9),
  /// Font size.
  /// -> length
  text-size: 9pt,
) = {
  import cetz.draw: rect, content, group, set-origin
  let (w, h) = size
  group(name: name, {
    set-origin(pos)
    rect((-w / 2, -h / 2), (w / 2, h / 2), fill: white, stroke: 0.8pt, name: "shape")
    if weak { rect((-w / 2 + 0.08, -h / 2 + 0.08), (w / 2 - 0.08, h / 2 - 0.08), stroke: 0.8pt) }
    content((0, 0), _text(body, text-size))
  })
}

/// CeTZ: a relationship (diamond; double frame for an identifying
/// relationship of a weak entity).
#let er-relationship(
  pos,
  name,
  body,
  weak: false,
  /// Size `(width, height)` of the diamond.
  /// -> array
  size: (2.4, 1.2),
  text-size: 9pt,
) = {
  import cetz.draw: line, content, group, set-origin
  let (w, h) = size
  group(name: name, {
    set-origin(pos)
    line((0, h / 2), (w / 2, 0), (0, -h / 2), (-w / 2, 0), close: true, fill: white, stroke: 0.8pt)
    if weak {
      let k = 0.85
      line((0, k * h / 2), (k * w / 2, 0), (0, -k * h / 2), (-k * w / 2, 0), close: true, stroke: 0.8pt)
    }
    content((0, 0), _text(body, text-size))
  })
}

/// CeTZ: an attribute (ellipse) connected to the entity or relationship
/// `of`. Key attributes are underlined; multi-valued attributes get a
/// double frame, derived attributes a dashed one.
#let er-attribute(
  pos,
  name,
  body,
  /// Name of the entity or relationship the attribute belongs to.
  /// -> string | none
  of: none,
  /// Key attribute (underlined).
  /// -> bool
  key: false,
  /// Multi-valued attribute (double ellipse).
  /// -> bool
  multi: false,
  /// Derived attribute (dashed ellipse).
  /// -> bool
  derived: false,
  /// Radii `(rx, ry)` of the ellipse; `auto` fits the text.
  /// -> array | auto
  radius: auto,
  text-size: 8.5pt,
) = {
  import cetz.draw: circle, content, line, group, set-origin, on-layer
  let label = _text(if key { underline(body) } else { body }, text-size)
  let r = if radius != auto { radius } else {
    let chars = if type(body) == str { body.len() } else { 6 }
    (calc.max(0.6, 0.11 * chars + 0.3), 0.38)
  }
  let st = if derived { (thickness: 0.8pt, dash: "dashed") } else { 0.8pt }
  group(name: name, {
    set-origin(pos)
    circle((0, 0), radius: r, fill: white, stroke: st)
    if multi { circle((0, 0), radius: (r.at(0) - 0.07, r.at(1) - 0.07), stroke: st) }
    content((0, 0), label)
  })
  if of != none {
    on-layer(-1, line(name, of, stroke: 0.8pt))
  }
}

/// CeTZ: the line between an entity and a relationship, with an optional
/// cardinality (1, n, m, or (min,max)). `total: true` draws a double line
/// (total participation).
#let er-link(
  /// Entity or relationship.
  /// -> string
  from,
  /// Relationship or entity.
  /// -> string
  to,
  /// Cardinality label placed on the line.
  /// -> string | content | none
  cardinality: none,
  /// Position of the label along the line (0 = `from`, 1 = `to`).
  /// -> float
  at: 0.5,
  /// Double line for total participation.
  /// -> bool
  total: false,
  text-size: 9pt,
) = {
  import cetz.draw: line, content, on-layer
  on-layer(-1, {
    line(from, to, stroke: if total { 2.6pt } else { 0.8pt }, name: "_er-link")
    if total { line(from, to, stroke: 1pt + white) }
  })
  if cardinality != none {
    content((name: "_er-link", anchor: at * 100%), box(fill: white, inset: 1.5pt, _text(cardinality, text-size)))
  }
}
