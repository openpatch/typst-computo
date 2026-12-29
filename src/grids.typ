// Grids for arrays: grey-scale images as two-dimensional arrays and
// one-dimensional arrays with their indices.

#let _accent = rgb("#eb811b")

// A mark is either (row, col) or ((row, col), color).
#let _marks(marks, default) = {
  let out = (:)
  for m in marks {
    let (pos, color) = if type(m.first()) == array { (m.first(), m.last()) } else { (m, default) }
    out.insert(str(pos.first()) + "," + str(pos.last()), color)
  }
  out
}

/// A grey-scale image as a grid of numbers (0 = black, 255 = white), the way
/// two-dimensional arrays are introduced with photo filters. Cells can be
/// framed, e.g. the pixel being computed and its neighbours.
///
/// ```example
/// #pixel-grid(
///   ((50, 60, 200), (40, 210, 230), (30, 190, 40)),
///   marks: ((1, 1), ((0, 1), blue)),
///   indices: true,
/// )
/// ```
///
/// -> content
#let pixel-grid(
  /// Rows of grey values (0–255). A cell may also hold a `color`.
  /// -> array
  values,
  /// Side length of a cell.
  /// -> length
  cell: 1cm,
  /// Print the value in each cell.
  /// -> bool
  show-values: true,
  /// Empty white cells of the same size, for students to fill in.
  /// -> bool
  blank: false,
  /// Framed cells: `(row, col)` or `((row, col), color)`.
  /// -> array
  marks: (),
  /// Default colour of a mark.
  /// -> color
  mark-color: _accent,
  /// Thickness of a mark.
  /// -> length
  mark-thickness: 2pt,
  /// Column indices above and row indices to the left.
  /// -> bool
  indices: false,
  /// Font size of the values.
  /// -> length
  size: 9pt,
  /// Grid lines.
  /// -> stroke
  stroke: 0.6pt,
) = {
  let rows = values.len()
  let cols = values.first().len()
  let marked = _marks(marks, mark-color)
  let cells = ()
  for (r, row) in values.enumerate() {
    if indices { cells.push(table.cell(stroke: none, text(size: size, fill: luma(110), str(r)))) }
    for (c, v) in row.enumerate() {
      let key = str(r) + "," + str(c)
      let fill = if blank { white } else if type(v) == color { v } else { luma(v) }
      let dark = not blank and type(v) != color and v < 115
      let label = if blank or not show-values or type(v) == color { [] } else {
        text(size: size, font: "DejaVu Sans Mono", fill: if dark { white } else { black }, str(v))
      }
      let extra = if key in marked { (stroke: mark-thickness + marked.at(key)) } else { (:) }
      cells.push(table.cell(fill: fill, ..extra, label))
    }
  }
  let header = if indices {
    (table.cell(stroke: none, []),) + range(cols).map(c => table.cell(stroke: none, text(size: size, fill: luma(110), str(c))))
  } else { () }
  table(
    columns: (if indices { (auto,) } else { () }) + (cell,) * cols,
    rows: (if indices { (auto,) } else { () }) + (cell,) * rows,
    inset: if indices { 3pt } else { 0pt },
    stroke: stroke,
    align: center + horizon,
    ..header,
    ..cells,
  )
}

/// A one-dimensional array as a row of boxes with the indices below.
///
/// ```example
/// #array-cells((85, 50, 81, 101), highlight: (0, 2))
/// ```
///
/// -> content
#let array-cells(
  /// The values; `none` gives an empty box.
  /// -> array
  values,
  /// Show the indices below the boxes.
  /// -> bool
  indices: true,
  /// Indices of highlighted boxes.
  /// -> array
  highlight: (),
  /// Fill of highlighted boxes.
  /// -> color
  highlight-fill: rgb("#fdeedd"),
  /// Width of a box.
  /// -> length
  cell: 1.1cm,
  /// Name of the array, written in front of it.
  /// -> string | content | none
  name: none,
  /// Font size.
  /// -> length
  size: 9pt,
) = {
  let n = values.len()
  let boxes = values.enumerate().map(((i, v)) => table.cell(
    fill: if i in highlight { highlight-fill } else { white },
    text(size: size, font: "DejaVu Sans Mono", if v == none { [] } else { [#v] }),
  ))
  let idx = if indices {
    range(n).map(i => table.cell(stroke: none, text(size: 0.85 * size, fill: luma(110), str(i))))
  } else { () }
  let lead = if name == none { () } else {
    (table.cell(stroke: none, align: right + horizon, text(size: size, if type(name) == str { raw(name) } else { name })),)
  }
  let lead-idx = if name == none or not indices { () } else { (table.cell(stroke: none, []),) }
  table(
    columns: (if name == none { () } else { (auto,) }) + (cell,) * n,
    rows: (cell * 0.75, auto),
    inset: 3pt,
    stroke: 0.6pt,
    align: center + horizon,
    ..lead,
    ..boxes,
    ..lead-idx,
    ..idx,
  )
}
