# Changelog

All notable changes to this project are documented in this file.

## [0.1.0] - unreleased

First release on Typst Universe.

### Added

- `code`, `code-style`: code listings with line numbers and highlighted lines.
- `class-box`, `object-box`, `member` and the CeTZ arrows `uml-inheritance`,
  `uml-realization`, `uml-association` for class and object diagrams.
- `pixel-grid` (grey-scale images as two-dimensional arrays, with marks,
  indices and a blank version) and `array-cells` (one-dimensional arrays).
- `spreadsheet` (spreadsheet excerpts) and `trace-table` (desk checks).
- `stack-diagram` and `queue-diagram` for the abstract data types.
- `linked-list` with named references and `null`.
- `binary-tree` with automatic layout, `search-tree` (binary search tree from an
  insertion order) and `preorder`, `inorder`, `postorder`.
- `graph-diagram` (directed/undirected, weighted, highlighted paths) and
  `adjacency-matrix`.
- `automaton` for DFA and NFA (start arrow, accepting states, loops, ε) and
  `automaton-table`; edges that would cross a node are bent automatically.
- `structogram`: Nassi-Shneiderman diagrams from StruktoLab pseudocode (German
  and English keywords) or a `.struktolab` file, with StruktoLab's colours and
  layout; checked against StruktoLab's own parser.
- `er-entity`, `er-relationship`, `er-attribute`, `er-link`: ER diagrams in
  Chen notation.
- `flowchart` with `fc-terminal`, `fc-process`, `fc-io`, `fc-decision`,
  `fc-blank` and `flowchart-symbol`.
- `turtle-grid` for turtle graphics, `ipo-chain` for the IPO model.
- `bit-lamps`, `place-values`, `truth-table` and the CeTZ `gate` for logic
  circuits (symbol centred, `blank: true` for exercise gates).
- Labels inside drawings ("null", "done") follow the document language
  (English and German).
- The package re-exports `cetz` (0.5.2) for drawings that combine its parts.
