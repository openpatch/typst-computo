// Abstract data types as drawn at school: stack, queue and binary tree.

#import "@preview/cetz:0.5.2"
#import "labels.typ": label

#let _accent-light = rgb("#fdeedd")
#let _grey = rgb("#68778d")
#let _cell(item, fill, width, size) = box(
  width: width,
  inset: (y: 0.45em),
  fill: fill,
  align(center, text(size: size, if type(item) == str { item } else { [#item] })),
)

/// A stack drawn as an open container, the top element above. `items` are
/// given in push order (bottom first), so `("A", "B", "C")` has `C` on top.
///
/// ```example
/// #stack-diagram(("A", "B", "C"), highlight: 2)
/// ```
///
/// -> content
#let stack-diagram(
  /// Elements in push order, bottom first.
  /// -> array
  items,
  /// Name of the reference to the top element; `none` hides it.
  /// -> string | content | none
  top-label: "top",
  /// Indices of highlighted elements (0 = bottom).
  /// -> int | array | none
  highlight: none,
  /// Fill of highlighted elements.
  /// -> color
  highlight-fill: _accent-light,
  /// Width of the container.
  /// -> length
  width: 2.2cm,
  /// Font size.
  /// -> length
  size: 10pt,
  /// Container stroke.
  /// -> stroke
  stroke: 1pt,
) = context {
  let marked = if highlight == none { () } else if type(highlight) == array { highlight } else { (highlight,) }
  let n = items.len()
  let cells = items.enumerate().rev().map(((i, it)) => _cell(it, if i in marked { highlight-fill } else { white }, width, size))
  let body = if n == 0 { v(1.6em) } else { stack(..cells.enumerate().map(((k, c)) => {
    if k < n - 1 { block(stroke: (bottom: 0.5pt + luma(150)), c) } else { c }
  })) }
  let container = block(stroke: (left: stroke, right: stroke, bottom: stroke), inset: (x: 3pt, top: 0.8em, bottom: 3pt), body)
  let ref = if type(top-label) == str { raw(top-label) } else { top-label }
  if top-label == none { container } else {
    let target = if n == 0 { text(fill: _grey, label("null")) } else { none }
    grid(
      columns: 2,
      column-gutter: 0.4em,
      align: (right + top, left + top),
      pad(top: 0.8em + 0.45em, text(size: size)[#ref #sym.arrow.r #if target != none [#target]]),
      container,
    )
  }
}

/// A queue drawn as a tube: the front element on the left leaves first, new
/// elements are added on the right. Optional arrows show dequeue and enqueue.
///
/// ```example
/// #queue-diagram(("Anna", "Ben", "Cem"), arrows: true)
/// ```
///
/// -> content
#let queue-diagram(
  /// Elements from front to back.
  /// -> array
  items,
  /// Name of the reference to the first element; `none` hides it.
  /// -> string | content | none
  front-label: "front",
  /// Name of the reference to the last element; `none` hides it.
  /// -> string | content | none
  back-label: none,
  /// Draw the arrows for dequeue (left) and enqueue (right).
  /// -> bool
  arrows: false,
  /// Indices of highlighted elements (0 = front).
  /// -> int | array | none
  highlight: none,
  /// Fill of highlighted elements.
  /// -> color
  highlight-fill: _accent-light,
  /// Width of one element.
  /// -> length
  cell: 1.6cm,
  /// Font size.
  /// -> length
  size: 10pt,
  /// Tube stroke.
  /// -> stroke
  stroke: 1pt,
) = {
  let marked = if highlight == none { () } else if type(highlight) == array { highlight } else { (highlight,) }
  let n = items.len()
  let ref(l) = if type(l) == str { raw(l) } else { l }
  let slots = calc.max(n, 1)
  let h = 1.9em
  let lab(i) = {
    let names = ()
    if front-label != none and i == 0 { names.push(ref(front-label)) }
    if back-label != none and i == n - 1 { names.push(ref(back-label)) }
    if names.len() == 0 or n == 0 { [] } else { text(size: size, stack(spacing: 0.15em, names.join([, ]), sym.arrow.b)) }
  }
  let arrow = text(size: 1.4 * size, sym.arrow.l)
  let side = if arrows { (auto,) } else { () }
  let sep = 0.5pt + luma(150)
  let tube-cell(i) = box(
    width: cell,
    height: h,
    stroke: (top: stroke, bottom: stroke, right: if i < slots - 1 { sep } else { none }),
    fill: if i in marked { highlight-fill } else { white },
    align(center + horizon, text(size: size, if n == 0 { [] } else { [#items.at(i)] })),
  )
  let end = box(width: 0.6em, height: h, stroke: (top: stroke, bottom: stroke))
  grid(
    columns: side + (0.6em,) + (cell,) * slots + (0.6em,) + side,
    align: center + bottom,
    row-gutter: 0.15em,
    ..(if arrows { ([],) } else { () }), [], ..range(slots).map(lab), [], ..(if arrows { ([],) } else { () }),
    ..(if arrows { (align(horizon, arrow),) } else { () }), end, ..range(slots).map(tube-cell), end,
    ..(if arrows { (align(horizon, arrow),) } else { () }),
  )
}

// ---------------------------------------------------------------------------
// Binary trees. A tree is a value (a leaf) or an array `(value, left, right)`;
// `none` is an empty subtree.

#let _bt(t) = if t == none { none } else if type(t) == array {
  (value: t.at(0), left: _bt(t.at(1, default: none)), right: _bt(t.at(2, default: none)))
} else { (value: t, left: none, right: none) }

/// Builds a binary search tree by inserting `values` in the given order.
/// The result can be passed to `binary-tree`, `preorder`, `inorder` or
/// `postorder`.
///
/// ```example
/// #binary-tree(search-tree((8, 3, 10, 1, 6, 14, 4, 7)))
/// ```
///
/// -> array
#let search-tree(
  /// Values in insertion order; equal values go to the right.
  /// -> array
  values,
) = {
  let insert(t, v) = if t == none { (v, none, none) } else {
    let (w, l, r) = t
    if v < w { (w, insert(l, v), r) } else { (w, l, insert(r, v)) }
  }
  let t = none
  for v in values { t = insert(t, v) }
  t
}

#let _order(t, kind) = {
  let n = if type(t) == dictionary or t == none { t } else { _bt(t) }
  if n == none { return () }
  let l = _order(n.left, kind)
  let r = _order(n.right, kind)
  if kind == "pre" { (n.value,) + l + r } else if kind == "in" { l + (n.value,) + r } else { l + r + (n.value,) }
}
/// The values of a tree in preorder (root, left, right).
/// -> array
#let preorder(tree) = _order(tree, "pre")
/// The values of a tree in inorder (left, root, right).
/// -> array
#let inorder(tree) = _order(tree, "in")
/// The values of a tree in postorder (left, right, root).
/// -> array
#let postorder(tree) = _order(tree, "post")

// In-order layout: x = position in inorder, y = depth.
#let _bt-layout(t, depth, start, show-empty) = {
  if t == none { return ((), start, none) }
  let left = if t.left == none and show-empty and t.at("empty", default: false) == false { (empty: true, value: none, left: none, right: none) } else { t.left }
  let right = if t.right == none and show-empty and t.at("empty", default: false) == false { (empty: true, value: none, left: none, right: none) } else { t.right }
  let (ln, i, lid) = _bt-layout(left, depth + 1, start, show-empty)
  let me = (value: t.value, x: i, d: depth, left: lid, right: none, empty: t.at("empty", default: false))
  let (rn, j, rid) = _bt-layout(right, depth + 1, i + 1, show-empty)
  me.right = rid
  (ln + (me,) + rn, j, i)
}

/// A binary tree with automatic layout. Nodes are circles; `show-empty`
/// draws the empty subtrees as small squares (useful when inserting into a
/// search tree).
///
/// ```example
/// #binary-tree(("+", ("*", 3, 4), 5), highlight: ("*",))
/// ```
///
/// -> content
#let binary-tree(
  /// The tree: a value or `(value, left, right)`, `none` for empty subtrees.
  /// -> any
  tree,
  /// Draw empty subtrees as small squares.
  /// -> bool
  show-empty: false,
  /// Values whose nodes are highlighted.
  /// -> array
  highlight: (),
  /// Fill of highlighted nodes.
  /// -> color
  highlight-fill: _accent-light,
  /// Node diameter in cm.
  /// -> float
  node-size: 0.8,
  /// Horizontal distance between neighbours in inorder, in cm.
  /// -> float
  dx: 0.75,
  /// Vertical distance between levels, in cm.
  /// -> float
  dy: 1.1,
  /// Font size.
  /// -> length
  size: 9pt,
) = {
  let t = if type(tree) == dictionary { tree } else { _bt(tree) }
  if t == none { return [] }
  let (nodes, _, _) = _bt-layout(t, 0, 0, show-empty)
  let pos = (:)
  for n in nodes { pos.insert(str(n.x), (n.x * dx, -n.d * dy)) }
  let r = node-size / 2
  cetz.canvas(length: 1cm, {
    import cetz.draw: line, circle, rect, content
    for n in nodes {
      for c in (n.left, n.right) {
        if c == none { continue }
        let (x1, y1) = pos.at(str(n.x))
        let (x2, y2) = pos.at(str(c))
        let len = calc.sqrt(calc.pow(x2 - x1, 2) + calc.pow(y2 - y1, 2))
        let child = nodes.find(m => m.x == c)
        let rc = if child.empty { node-size / 5 } else { r }
        line((x1 + (x2 - x1) * r / len, y1 + (y2 - y1) * r / len),
          (x2 - (x2 - x1) * rc / len, y2 - (y2 - y1) * rc / len), stroke: 0.8pt)
      }
    }
    for n in nodes {
      let p = pos.at(str(n.x))
      if n.empty {
        let s = node-size / 5
        rect((p.at(0) - s, p.at(1) - s), (p.at(0) + s, p.at(1) + s), stroke: 0.6pt + luma(120))
      } else {
        circle(p, radius: r, stroke: 0.8pt, fill: if n.value in highlight { highlight-fill } else { white })
        content(p, text(size: size, [#n.value]))
      }
    }
  })
}
