// UML class and object diagrams in the style of school textbooks:
// boxes are plain content, arrows are CeTZ draw commands so that a whole
// diagram can be laid out freely on one canvas.

#import "@preview/cetz:0.5.2"

/// One line of a class box: an attribute or a method, typeset as code.
/// Static members are underlined, abstract ones set in italics.
///
/// ```example
/// #member("+ getAnzahl(): int", static: true)
/// ```
///
/// -> content
#let member(
  /// The member as written in the diagram, e.g. `"- name: String"`.
  /// -> string | content
  body,
  /// Underline the member (class attribute / class method).
  /// -> bool
  static: false,
  /// Set the member in italics (abstract method).
  /// -> bool
  abstract: false,
) = {
  let t = if type(body) == str { raw(body) } else { body }
  if static { t = underline(t) }
  if abstract { t = emph(t) }
  t
}

#let _lines(items) = if items.len() == 0 { v(0.3em) } else {
  items.map(i => if type(i) == str { raw(i) } else { i }).join(linebreak())
}

// A box of stacked compartments separated by rules. With `width: auto` it is
// as wide as its widest compartment (measured), so it also works inside a
// CeTZ canvas, where an auto-sized block has no width to fill.
#let _uml-box(header, parts, width, size, fill, stroke) = context {
  let styled(c) = {
    set text(size: size)
    set par(leading: 0.5em, spacing: 0.5em, justify: false)
    c
  }
  let cell(c, mittig: false) = block(width: 100%, inset: 4pt, if mittig { align(center, c) } else { c })
  let w = if width != auto { width } else {
    let all = (header,) + parts
    calc.max(..all.map(c => measure(styled(block(inset: 4pt, c))).width))
  }
  block(stroke: stroke, width: w, fill: fill, breakable: false, styled({
    set align(left)
    cell(header, mittig: true)
    for p in parts {
      line(length: 100%, stroke: stroke)
      cell(p)
    }
  }))
}

/// A class box with name, attributes and methods.
///
/// ```example
/// #class-box(
///   "Platz",
///   attributes: ("- reihe: int", "- belegt: boolean"),
///   methods: ("+ buche(): boolean", member("+ preisInCent(): int", abstract: true)),
///   abstract: true,
/// )
/// ```
///
/// -> content
#let class-box(
  /// Class name.
  /// -> string | content
  name,
  /// Attribute lines; strings are set as code, use `member` for static ones.
  /// -> array
  attributes: (),
  /// Method lines.
  /// -> array
  methods: (),
  /// Abstract class: name in italics with «abstract» above it.
  /// -> bool
  abstract: false,
  /// Stereotype shown above the name, e.g. `"interface"`.
  /// -> string | none
  stereotype: none,
  /// Width of the box.
  /// -> length | auto
  width: auto,
  /// Font size.
  /// -> length
  size: 8pt,
  /// Box fill.
  /// -> color
  fill: white,
  /// Box stroke.
  /// -> stroke
  stroke: 0.6pt,
) = {
  let marker = if stereotype != none { stereotype } else if abstract { "abstract" } else { none }
  let header = [
    #if marker != none [#text(size: 0.9em, raw("<<" + marker + ">>")) \ ]
    #text(weight: "bold", size: 1.1em, {
      let n = if type(name) == str { raw(name) } else { name }
      if abstract { emph(n) } else { n }
    })
  ]
  _uml-box(header, (_lines(attributes), _lines(methods)), width, size, fill, stroke)
}

/// An object box for object diagrams: underlined `name : Class` and the
/// current attribute values.
///
/// ```example
/// #object-box("e1", class: "Ereignis", attributes: ("id = 1", "kontext = \"Tür\""))
/// ```
///
/// -> content
#let object-box(
  /// Object name; empty for an anonymous object (`: Class`).
  /// -> string
  name,
  /// Class name.
  /// -> string | none
  class: none,
  /// Attribute values, e.g. `"id = 1"`.
  /// -> array
  attributes: (),
  /// Width of the box.
  /// -> length | auto
  width: auto,
  /// Font size.
  /// -> length
  size: 8pt,
  /// Box fill.
  /// -> color
  fill: white,
  /// Box stroke.
  /// -> stroke
  stroke: 0.6pt,
) = {
  let title = if class == none { name } else { name + " : " + class }
  let header = text(weight: "bold", size: 1.1em, underline(raw(title)))
  _uml-box(header, if attributes.len() > 0 { (_lines(attributes),) } else { () }, width, size, fill, stroke)
}

/// CeTZ: inheritance arrow (hollow triangle at the superclass). `from` and
/// `to` are anchors of named elements, typically `"sub.north"` and
/// `"super.south"`. The line runs up, across and up again, so several
/// subclasses share one arrowhead.
///
/// ```example
/// #cetz.canvas({
///   import cetz.draw: *
///   content((0, 0), class-box("Tier"), name: "a", anchor: "north")
///   content((-2, -2.5), class-box("Hund"), name: "b", anchor: "north")
///   content((2, -2.5), class-box("Katze"), name: "c", anchor: "north")
///   uml-inheritance("b.north", "a.south")
///   uml-inheritance("c.north", "a.south")
/// })
/// ```
#let uml-inheritance(
  /// Anchor at the subclass.
  from,
  /// Anchor at the superclass.
  to,
  /// Height of the shared horizontal segment above `from` (canvas units).
  /// -> float
  rise: 0.5,
  /// Line stroke.
  /// -> stroke
  stroke: 0.6pt,
) = {
  import cetz.draw: rect, line, circle, content, group, set-origin, anchor
  line(
    from,
    (rel: (0, rise)),
    ((), "-|", to),
    to,
    mark: (end: (symbol: ">", fill: white, scale: 1.4)),
    stroke: stroke,
  )
}

/// CeTZ: interface realization (dashed line, hollow triangle).
#let uml-realization(from, to, rise: 0.5, stroke: 0.6pt) = {
  import cetz.draw: rect, line, circle, content, group, set-origin, anchor
  line(
    from,
    (rel: (0, rise)),
    ((), "-|", to),
    to,
    mark: (end: (symbol: ">", fill: white, scale: 1.4)),
    stroke: (thickness: 0.6pt, dash: "dashed") + stroke,
  )
}

/// CeTZ: directed association with optional role name (above the line,
/// near the target) and multiplicity (below, near the target).
///
/// ```example
/// #cetz.canvas({
///   import cetz.draw: *
///   content((0, 0), class-box("Kinosaal"), name: "a", anchor: "east")
///   content((4, 0), class-box("Platz"), name: "b", anchor: "west")
///   uml-association("a.east", "b.west", role: "plaetze", multiplicity: "*")
/// })
/// ```
#let uml-association(
  /// Start anchor.
  from,
  /// End anchor (arrowhead).
  to,
  /// Role or attribute name shown near the target.
  /// -> string | content | none
  role: none,
  /// Multiplicity shown near the target, e.g. `"*"` or `"0..1"`.
  /// -> string | content | none
  multiplicity: none,
  /// Draw an arrowhead (navigable association).
  /// -> bool
  directed: true,
  /// Diamond at the start: `none`, `"aggregation"` or `"composition"`.
  /// -> string | none
  whole: none,
  /// Line stroke.
  /// -> stroke
  stroke: 0.6pt,
) = {
  import cetz.draw: rect, line, circle, content, group, set-origin, anchor
  let marks = (:)
  if directed { marks.insert("end", "straight") }
  if whole == "aggregation" { marks.insert("start", (symbol: "diamond", fill: white, scale: 1.3)) }
  if whole == "composition" { marks.insert("start", (symbol: "diamond", fill: black, scale: 1.3)) }
  line(from, to, mark: marks, stroke: stroke, name: "_assoc")
  let small(t) = text(size: 7.5pt, if type(t) == str { raw(t) } else { t })
  if role != none {
    content((name: "_assoc", anchor: 85%), small(role), anchor: "south", padding: 0.12)
  }
  if multiplicity != none {
    content((name: "_assoc", anchor: 92%), small(multiplicity), anchor: "north", padding: 0.12)
  }
}
