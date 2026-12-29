// Bits, number systems and logic gates.

#import "@preview/cetz:0.5.2"

#let _bits(pattern) = {
  if type(pattern) == str { pattern.clusters().filter(c => c in ("0", "1")).map(c => c == "1") } else {
    pattern.map(b => b == true or b == 1)
  }
}

/// A row of lamps that are on or off — bits made visible.
///
/// ```example
/// #bit-lamps("1011")
/// ```
///
/// -> content
#let bit-lamps(
  /// The bits: a string like `"1011"` or an array of `bool`/`0`/`1`.
  /// -> string | array
  pattern,
  /// Colour of a lamp that is on.
  /// -> color
  on: rgb("#f2c230"),
  /// Colour of a lamp that is off.
  /// -> color
  off: luma(85%),
  /// Lamp diameter.
  /// -> length
  size: 0.9em,
  /// Write 1/0 below each lamp.
  /// -> bool
  digits: false,
) = {
  let bits = _bits(pattern)
  stack(dir: ltr, spacing: size * 0.6, ..bits.map(b => stack(
    spacing: 0.3em,
    circle(radius: size / 2, fill: if b { on } else { off }, stroke: 0.8pt + luma(40%)),
    if digits { align(center, text(size: 0.8em, if b { "1" } else { "0" })) },
  )))
}

/// A place-value table for a number in base 2, 8 or 16: the values of the
/// places in the header, the digits below. `blank: true` leaves the digits
/// empty for exercises.
///
/// ```example
/// #place-values(45, digits: 8)
/// ```
///
/// -> content
#let place-values(
  /// The number to show; `none` for an empty table.
  /// -> int | none
  number,
  /// The base.
  /// -> int
  base: 2,
  /// Number of places; `auto` uses as many as needed.
  /// -> int | auto
  digits: auto,
  /// Show the place values as powers (2⁷) instead of numbers (128).
  /// -> bool
  powers: false,
  /// Empty digit row.
  /// -> bool
  blank: false,
  /// Cell width.
  /// -> length
  cell: 1.1cm,
  /// Font size.
  /// -> length
  size: 9pt,
) = {
  assert(base >= 2 and base <= 16, message: "base must be between 2 and 16")
  assert(number == none or (type(number) == int and number >= 0), message: "number must be a non-negative int")
  let needed = if number == none or number == 0 { 1 } else {
    let k = 0
    while calc.pow(base, k) <= number { k += 1 }
    k
  }
  let n = if digits == auto { needed } else { digits }
  assert(n >= needed, message: "the number needs " + str(needed) + " digits")
  let symbols = "0123456789ABCDEF"
  let ds = range(n).rev().map(k => {
    if number == none or blank { [] } else {
      let d = calc.rem(calc.quo(number, calc.pow(base, k)), base)
      raw(symbols.at(d))
    }
  })
  table(
    columns: (cell,) * n,
    align: center + horizon,
    stroke: 0.6pt,
    fill: (x, y) => if y == 0 { luma(235) },
    ..range(n).rev().map(k => text(size: size, weight: "bold",
      if powers { $#base^#k$ } else { str(calc.pow(base, k)) })),
    ..ds.map(d => text(size: size, d)),
  )
}

// ---------------------------------------------------------------------------
// Logic gates in DIN EN 60617 style (rectangle with symbol), as used in
// German school books.

#let _gate-symbol = (
  "and": "&",
  "or": "≥1",
  "xor": "=1",
  "not": "1",
  "nand": "&",
  "nor": "≥1",
  "xnor": "=1",
  "buffer": "1",
)

/// CeTZ: a logic gate at `pos` with name `name`. Anchors for wiring:
/// `"<name>.in-1"`, `"<name>.in-2"`, … and `"<name>.out"`. Inverted outputs
/// (`not`, `nand`, `nor`, `xnor`) get the negation circle. The symbol sits
/// in the centre of the box. `blank: true` draws an empty dashed box with a
/// question mark for exercises ("which gate belongs here?"); `kind` then only
/// sets the default number of inputs.
///
/// ```example
/// #cetz.canvas({
///   import cetz.draw: *
///   gate((0, 0), "and", name: "u")
///   gate((0, -2), "or", name: "o")
///   line((-1.2, 0.4), "u.in-1")
///   line("u.out", (1.6, 0))
/// })
/// ```
#let gate(
  /// Centre of the gate.
  pos,
  /// `"and"`, `"or"`, `"xor"`, `"not"`, `"nand"`, `"nor"`, `"xnor"` or `"buffer"`.
  /// -> string
  kind,
  /// Name for the anchors.
  /// -> string
  name: "gate",
  /// Number of inputs; `not` and `buffer` have one.
  /// -> int | auto
  inputs: auto,
  /// Size of the box (width, height) in canvas units.
  /// -> array
  size: (1, 1.4),
  /// Line stroke.
  /// -> stroke
  stroke: 0.7pt,
  /// Font size of the symbol.
  /// -> length
  text-size: 9pt,
  /// Empty dashed box with "?" instead of the symbol, without negation circle.
  /// -> bool
  blank: false,
) = {
  import cetz.draw: rect, line, circle, content, group, set-origin, anchor
  assert(kind in _gate-symbol, message: "unknown gate: " + kind)
  let n = if inputs == auto { if kind in ("not", "buffer") { 1 } else { 2 } } else { inputs }
  let (w, h) = size
  let inverted = not blank and kind in ("not", "nand", "nor", "xnor")
  group(name: name, {
    set-origin(pos)
    if blank {
      rect((-w / 2, -h / 2), (w / 2, h / 2), stroke: (paint: gray, thickness: 0.8pt, dash: "dashed"))
      content((0, 0), text(size: text-size * 1.5, fill: gray, "?"))
    } else {
      rect((-w / 2, -h / 2), (w / 2, h / 2), stroke: stroke)
      content((0, 0), text(size: text-size, _gate-symbol.at(kind)))
    }
    let r = 0.09
    if inverted { circle((w / 2 + r, 0), radius: r, stroke: stroke) }
    anchor("out", (w / 2 + if inverted { 2 * r } else { 0 }, 0))
    for i in range(n) {
      let y = h / 2 - h * (i + 1) / (n + 1)
      anchor("in-" + str(i + 1), (-w / 2, y))
    }
  })
}

/// A complete truth table for a Boolean function of the named inputs.
///
/// ```example
/// #truth-table(("A", "B"), (("A ∧ B", (a, b) => a and b), ("A ∨ B", (a, b) => a or b)))
/// ```
///
/// -> content
#let truth-table(
  /// Input names.
  /// -> array
  inputs,
  /// Output columns as `(heading, function)`; the function receives one
  /// bool per input. A heading alone gives an empty column for exercises.
  /// -> array
  outputs,
  /// Cell width.
  /// -> length
  cell: 1.4cm,
  /// Font size.
  /// -> length
  size: 9pt,
) = {
  let n = inputs.len()
  let cols = outputs.map(o => if type(o) == array { o } else { (o, none) })
  let rows = range(calc.pow(2, n)).map(k => range(n).map(i => calc.rem(calc.quo(k, calc.pow(2, n - 1 - i)), 2) == 1))
  let bit(b) = text(size: size, font: "DejaVu Sans Mono", if b { "1" } else { "0" })
  table(
    columns: (cell,) * (n + cols.len()),
    align: center + horizon,
    stroke: (x, y) => (
      bottom: if y == 0 { 1pt } else { 0.5pt },
      left: if x == n { 1pt } else if x > 0 { 0.5pt },
    ),
    ..inputs.map(i => text(size: size, weight: "bold", i)),
    ..cols.map(c => text(size: size, weight: "bold", c.first())),
    ..rows.map(r => r.map(bit) + cols.map(c => if c.last() == none { [] } else { bit(c.last()(..r)) })).flatten(),
  )
}
