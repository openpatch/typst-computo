// Tables for computer science lessons: spreadsheet excerpts and trace tables.

#import "labels.typ": label

#let _letters(n) = range(n).map(i => {
  let s = ""
  let k = i
  while true {
    s = str.from-unicode(65 + calc.rem(k, 26)) + s
    k = calc.quo(k, 26) - 1
    if k < 0 { break }
  }
  s
})

/// An excerpt from a spreadsheet (LibreOffice Calc, Excel): grey column
/// letters and row numbers around the cells.
///
/// ```example
/// #spreadsheet(
///   ([Artikel], [Preis], [Anzahl], [Summe]),
///   ([Heft], [1,20 €], [3], [`=B2*C2`]),
///   start: 1,
/// )
/// ```
///
/// -> content
#let spreadsheet(
  /// Column letters; `auto` derives A, B, C, … from the longest row.
  /// -> array | auto
  columns: auto,
  /// First column letter when `columns` is auto, e.g. `"C"` for an excerpt
  /// that starts in column C.
  /// -> string
  first-column: "A",
  /// Number of the first row.
  /// -> int
  start: 1,
  /// Widths of the data columns.
  /// -> array | auto
  widths: auto,
  /// Font size.
  /// -> length
  size: 9pt,
  /// Fill of the header cells.
  /// -> color
  header-fill: luma(225),
  /// The rows, each an array of cell contents.
  ..rows,
) = {
  let rows = rows.pos()
  let n = calc.max(..rows.map(r => r.len()))
  let letters = if columns == auto {
    let all = _letters(n + 26)
    let from = all.position(l => l == first-column)
    all.slice(from, from + n)
  } else { columns }
  let n = letters.len()
  let pad(r) = r + ([],) * (n - r.len())
  table(
    columns: (2.2em,) + if widths == auto { (auto,) * n } else { widths },
    fill: (x, y) => if x == 0 or y == 0 { header-fill },
    align: (x, y) => if x == 0 or y == 0 { center + horizon } else { left + horizon },
    stroke: 0.5pt + luma(140),
    inset: 5pt,
    [], ..letters.map(l => text(size: size, weight: "bold", l)),
    ..rows.enumerate().map(((i, r)) => (
      text(size: size, str(start + i)),
      ..pad(r).map(c => text(size: size, c)),
    )).flatten(),
  )
}

/// A trace table (desk check): one column per variable, one row per step.
/// Given rows are filled in, `blank` adds empty rows for students.
///
/// ```example
/// #trace-table(("zahl", "schritte"), rows: ((12, 0), (6, 1)), blank: 3)
/// ```
///
/// -> content
#let trace-table(
  /// Variable names (set as code).
  /// -> array
  variables,
  /// Rows of values.
  /// -> array
  rows: (),
  /// Number of additional empty rows.
  /// -> int
  blank: 0,
  /// Extra first column with the program line of each step; then every row
  /// starts with the line number.
  /// -> bool
  line-column: false,
  /// Width of a column.
  /// -> length
  width: 2.4cm,
  /// Height of an empty row.
  /// -> length
  row-height: 0.65cm,
  /// Font size.
  /// -> length
  size: 9pt,
) = context {
  let head = (if line-column { (label("line"),) } else { () }) + variables
  let n = head.len()
  table(
    columns: (width,) * n,
    rows: (auto,) + (row-height,) * (rows.len() + blank),
    align: center + horizon,
    stroke: 0.6pt,
    table.header(..head.enumerate().map(((i, v)) => text(size: size, weight: "bold",
      if line-column and i == 0 { v } else { raw(v) }))),
    ..rows.map(r => r.map(v => text(size: size, font: "DejaVu Sans Mono", [#v]))).flatten(),
    ..([],) * (blank * n),
  )
}
