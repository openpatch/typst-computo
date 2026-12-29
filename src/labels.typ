// Labels that appear inside drawings. They follow the document language
// (`set text(lang: "de")`); English is the fallback.

#let _labels = (
  en: (null: "null", done: "done", line: "line"),
  de: (null: "null", done: "fertig", line: "Zeile"),
)

/// Returns the label `key` in the current document language. Needs context.
#let label(key) = _labels.at(text.lang, default: _labels.en).at(key)
