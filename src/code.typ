// computo — building blocks for computer science teaching materials:
// styled code blocks with line numbers and line highlighting.
//
// Designed for Typst Universe: English API, self-contained, no house
// template dependencies.

/// Accent colour (metropolis orange), used for highlighted code lines.
/// -> color
#let accent = rgb("#eb811b")

/// Light tint of `accent`, default fill of highlighted code lines.
/// -> color
#let accent-light = rgb("#fdeedd")

/// Dark shade of `accent`, readable as text on white or on `accent-light`.
/// -> color
#let accent-dark = rgb("#a85c10")

// Renders a single raw line: optional line number gutter plus the line
// body, with a tinted background when the line is highlighted.
#let _render-line(
  l,
  line-numbers: false,
  gutter: 0em,
  number-fill: luma(155),
  number-size: 7pt,
  highlight: (),
  highlight-fill: accent-light,
) = {
  let number = if line-numbers {
    box(width: gutter, inset: (x: 2pt), text(size: number-size, fill: number-fill, align(right, str(l.number))))
  }
  let body = if line-numbers { h(0.7em) + l.body } else { l.body }
  if highlight.contains(l.number) {
    box(width: 100%, fill: highlight-fill, radius: 2pt, outset: (y: 1pt), number + body)
  } else {
    number + body
  }
}

/// Builds a show rule that renders block code (fenced ``` blocks) in a
/// rounded grey box, the way school worksheets need it: compact type,
/// optional line numbers, optional highlighted lines for "mark the line
/// that ..." tasks.
///
/// Apply it once per document:
///
/// ```example
/// #show raw.where(block: true): code-style(line-numbers: true)
///
/// ```typst
/// let x = 1
/// ```
/// ```
///
/// The returned function expects the matched `raw` element.
/// -> function
#let code-style(
  /// Background fill of the code box.
  /// -> color
  fill: luma(246),
  /// Padding inside the code box.
  /// -> dictionary
  inset: (x: 7pt, y: 6pt),
  /// Corner radius of the code box.
  /// -> length
  radius: 3pt,
  /// Font size of the code.
  /// -> length
  size: 8.5pt,
  /// Whether the box may break across pages. Set `true` for long listings.
  /// -> bool
  breakable: false,
  /// Whether line numbers are drawn.
  /// -> bool
  line-numbers: false,
  /// Line numbers to highlight, e.g. `(3, 4)`.
  /// -> array
  highlight: (),
  /// Background fill of highlighted lines.
  /// -> color
  highlight-fill: accent-light,
  /// Colour of the line numbers.
  /// -> color
  number-fill: luma(155),
  /// Font size of the line numbers.
  /// -> length
  number-size: 7pt,
) = it => {
  let max-no = if it.lines.len() > 0 { it.lines.last().number } else { 1 }
  let gutter = str(max-no).len() * 0.55em + 0.6em
  block(
    fill: fill,
    inset: inset,
    radius: radius,
    width: 100%,
    breakable: breakable,
    {
      show raw.line: l => _render-line(
        l,
        line-numbers: line-numbers,
        gutter: gutter,
        number-fill: number-fill,
        number-size: number-size,
        highlight: highlight,
        highlight-fill: highlight-fill,
      )
      set text(size: size)
      it
    },
  )
}

/// Renders one code block with the same styling as `code-style`, without
/// needing a show rule — for places where a document mixes styled and
/// unstyled code.
///
/// `body` may be a string (optionally with `lang` for highlighting) or an
/// existing raw block.
///
/// ```example
/// #code("let x = 1\nlet y = 2", lang: "rust", line-numbers: true, highlight: (2,))
/// ```
///
/// -> content
#let code(
  /// The code: a string or a raw block.
  /// -> string | content
  body,
  /// Language for syntax highlighting when `body` is a string.
  /// -> string
  lang: none,
  /// Same options as `code-style`.
  fill: luma(246),
  inset: (x: 7pt, y: 6pt),
  radius: 3pt,
  size: 8.5pt,
  breakable: false,
  line-numbers: false,
  highlight: (),
  highlight-fill: accent-light,
  number-fill: luma(155),
  number-size: 7pt,
) = {
  let raw-elem = if type(body) == str { raw(body, lang: lang, block: true) } else { body }
  // Realize the raw through a local show rule, so `raw.lines` is available
  // to code-style exactly as in the document-wide case.
  block[
    #show raw.where(block: true): code-style(
      fill: fill,
      inset: inset,
      radius: radius,
      size: size,
      breakable: breakable,
      line-numbers: line-numbers,
      highlight: highlight,
      highlight-fill: highlight-fill,
      number-fill: number-fill,
      number-size: number-size,
    )
    #raw-elem
  ]
}
