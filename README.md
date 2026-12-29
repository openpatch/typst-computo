# computo

Building blocks for computer science teaching materials: code listings, UML
class and object diagrams, ER diagrams, arrays and grey-scale images,
spreadsheet excerpts, trace tables, stacks, queues, linked lists, binary trees,
graphs, finite automata (DFA/NFA), flowcharts, structograms, turtle grids, the
IPO model, bits, number systems, truth tables and logic gates — in the notation
of school textbooks, ready for worksheets, slides and exams.

```typst
#import "@preview/computo:0.1.0": *
```

Labels inside the drawings ("null", "done", "line") follow the document
language; English and German are built in (`#set text(lang: "de")`). The package
re-exports [CeTZ](https://typst.app/universe/package/cetz) 0.5.2 as `cetz`, so
diagrams that combine class boxes and arrows or wire logic gates need no
further import. computo requires Typst 0.14 or newer.

## Code listings

`code-style` styles every fenced code block of a document; `code` styles a
single one. Both can number lines and highlight lines, e.g. for "mark the
lines that …" tasks.

<!-- bild: code width=11cm -->
```typst
#import "@preview/computo:0.1.0": *

#code(
  "zahl = 12\nwhile zahl > 1:\n    zahl = zahl // 2\nprint(zahl)",
  lang: "python",
  line-numbers: true,
  highlight: (2, 3),
)
```

![Code listing with line numbers and two highlighted lines](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/code.png)

For a whole document: `#show raw.where(block: true): code-style(line-numbers: true)`.

## Class and object diagrams

`class-box` and `object-box` are ordinary content and size themselves to their
text. Strings are set as code; `member(..., static: true)` underlines a class
attribute, `abstract: true` sets an abstract method in italics. Inside a
`cetz.canvas`, the arrows `uml-inheritance`, `uml-realization` and
`uml-association` connect the boxes by their anchors.

<!-- bild: uml -->
```typst
#import "@preview/computo:0.1.0": *

#cetz.canvas({
  import cetz.draw: *
  content((0, 0), name: "platz", anchor: "north", class-box(
    "Platz",
    attributes: ("- reihe: int", "- belegt: boolean"),
    methods: ("+ buche(): boolean", member("+ preisInCent(): int", abstract: true)),
    abstract: true,
  ))
  content((-2.2, -4.2), class-box("Standardplatz"), name: "std", anchor: "north")
  content((2.2, -4.2), class-box("Loge", attributes: ("- mitGetraenk: boolean",)),
    name: "loge", anchor: "north")
  uml-inheritance("std.north", "platz.south")
  uml-inheritance("loge.north", "platz.south")
  content((-5.5, -1.45), class-box("Kinosaal"), name: "saal", anchor: "east")
  uml-association("saal.east", (-1.85, -1.45), role: "plaetze", multiplicity: "*")
})

#object-box("e1", class: "Ereignis", attributes: ("id = 1", "kontext = \"Haustür\""))
```

![Class diagram with an abstract class, two subclasses and an association; an object box](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/uml.png)

## Arrays and grey-scale images

`pixel-grid` shows a grey-scale image as a two-dimensional array (0 = black,
255 = white). `marks` frames cells, `indices` adds row and column numbers,
`blank: true` gives an empty grid of the same size for answers. `array-cells`
shows a one-dimensional array with its indices.

<!-- bild: grids -->
```typst
#import "@preview/computo:0.1.0": *

#grid(columns: 3, gutter: 1em,
  pixel-grid(((50, 60, 200), (40, 210, 230), (30, 190, 40)),
    marks: ((1, 1), ((0, 1), blue), ((1, 0), blue)), indices: true),
  pixel-grid(((0, 0, 0), (0, 0, 0), (0, 0, 0)), blank: true),
  array-cells((85, 50, 81, 101, 121), highlight: (0, 2, 3, 4), name: "fitwerte"),
)
```

![A grey-scale grid with marked cells and indices, an empty grid and a one-dimensional array](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/grids.png)

## Spreadsheets and trace tables

`spreadsheet` draws an excerpt of a spreadsheet with column letters and row
numbers (`first-column` and `start` for excerpts that do not start in A1).
`trace-table` is a desk check: given rows are filled in, `blank` adds empty
rows, `line-column` adds the program line of each step.

<!-- bild: tables -->
```typst
#import "@preview/computo:0.1.0": *

#grid(columns: 2, gutter: 1.5em,
  spreadsheet(
    ([Artikel], [Preis in €], [Anzahl], [Summe]),
    ([Heft], [1,20], [3], [`=B2*C2`]),
    ([Stift], [0,80], [5], []),
  ),
  trace-table(("zahl", "schritte"), rows: ((12, 0), (6, 1)), blank: 3),
)
```

![A spreadsheet excerpt and a trace table with two filled and three empty rows](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/tables.png)

## Stacks and queues

`stack-diagram` draws a stack as an open container (items in push order, the
last one on top); `queue-diagram` draws a queue as a tube with the front on the
left. Both mark their reference (`top`, `front`, optionally `back`) like the
classes `Stack` and `Queue` of the German Abitur, and highlight elements.

<!-- bild: stack-queue -->
```typst
#import "@preview/computo:0.1.0": *

#grid(columns: 2, gutter: 2em, align: bottom,
  stack-diagram(("A", "B", "C"), highlight: 2),
  queue-diagram(("Anna", "Ben", "Cem"), back-label: "back", arrows: true),
)
```

![A stack with C on top and a queue from Anna to Cem](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/stack-queue.png)

## Linked lists

`linked-list` draws the nodes, the references between them and `null` at the
end. Named references point from above; several references to one node are
listed together. An empty list shows every reference pointing to `null`.

<!-- bild: list -->
```typst
#import "@preview/computo:0.1.0": *

#linked-list(("Anna", "Ben", "Cem", "Dora"), pointers: (head: 0, tail: 3), highlight: 3)
#linked-list((), pointers: (head: none, tail: none))
```

![A linked list with head and tail and a highlighted node; an empty list](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/list.png)

## Binary trees

`binary-tree` lays out a tree given as nested arrays `(value, left, right)`
(`none` for an empty subtree, a plain value for a leaf). `search-tree` builds a
binary search tree from an insertion order; `preorder`, `inorder` and
`postorder` return the values in that order, e.g. for model solutions.
`show-empty: true` draws empty subtrees as small squares.

<!-- bild: tree -->
```typst
#import "@preview/computo:0.1.0": *

#let t = search-tree((8, 3, 10, 1, 6, 14, 4, 7))
#grid(columns: 2, gutter: 2em,
  binary-tree(t, highlight: (6,)),
  binary-tree(("+", ("*", 3, 4), 5), show-empty: true),
)
Inorder: #inorder(t).map(str).join(", ")
```

![A binary search tree and an expression tree with empty subtrees](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/tree.png)

## Graphs and finite automata

`graph-diagram` draws a graph from named nodes with positions (in cm) and edges
`(from, to)` or `(from, to, weight)`; `directed: true` adds arrows and bends
opposite edges apart, `highlight-edges` marks a path. `adjacency-matrix` gives
the matching table.

`automaton` draws a DFA or NFA: a start arrow, accepting states as double
circles, loops, merged labels (`"a, b"`) and ε-transitions. `automaton-table`
takes the same arguments and gives the transition table (sets for an NFA).

<!-- bild: graph -->
```typst
#import "@preview/computo:0.1.0": *

#let nodes = (A: (0, 0), B: (2.5, 0.8), C: (2.5, -1), D: (5, 0))
#let edges = (("A", "B", 4), ("A", "C", 2), ("B", "D", 5), ("C", "D", 8), ("B", "C", 1))
#grid(columns: 2, gutter: 2em, align: horizon,
  graph-diagram(nodes, edges, highlight-edges: (("A", "C"), ("C", "B"), ("B", "D"))),
  adjacency-matrix(nodes, edges),
)

#let dfa = (
  states: (q0: (0, 0), q1: (2.5, 0), q2: (5, 0)),
  transitions: (("q0", "q0", "b"), ("q0", "q1", "a"), ("q1", "q1", "a"),
                ("q1", "q2", "b"), ("q2", "q1", "a"), ("q2", "q0", "b")),
  start: "q0",
  accept: ("q2",),
)
#grid(columns: 2, gutter: 2em, align: horizon, automaton(..dfa), automaton-table(..dfa))
```

![A weighted graph with a highlighted path, its adjacency matrix, a DFA and its transition table](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/graph.png)

## Flowcharts

`flowchart` lays out nodes from top to bottom: `fc-terminal` (start/end),
`fc-process` (instruction), `fc-io` (input/output, loop header), `fc-decision`
(condition) and `fc-blank` (empty shape for students). `loop` draws the jump
back on the left, `exit` the loop exit on the right. `flowchart-symbol` draws a
single shape, e.g. for a legend.

<!-- bild: flowchart -->
```typst
#import "@preview/computo:0.1.0": *

#flowchart(
  (fc-terminal[Start], fc-io[repeat 4 times], fc-process[forward(50)],
   fc-process[left(90)], fc-terminal[End]),
  loop: (from: 3, to: 1),
  exit: (from: 1, to: 4),
)
```

![A flowchart with a loop that draws a square](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/flowchart.png)

## Structograms

`structogram` draws a Nassi-Shneiderman diagram (DIN 66261) from the pseudocode
of [StruktoLab](https://struktolab.openpatch.org) — the same text, the same
colours and the same layout as the StruktoLab editor. A `.struktolab` file can
be passed directly: `#structogram(json("factorial.struktolab"))`.

German and English keywords (`lang: "de"` / `"en"`, default: the document
language): `falls …:` / `if …:` with `sonst:` / `else:`, `unterscheide …:` /
`switch …:` with `fall …:` / `case …:`, `wiederhole solange …:` /
`repeat while …:`, `wiederhole für …:` / `repeat for …:`, `wiederhole:` …
`solange …` / `repeat:` … `while …`, `eingabe(…)` / `input(…)`, `ausgabe(…)` /
`output(…)`, `funktion f(a):` / `function f(a):`, `versuche:` / `try:` with
`fange …:` / `catch …:`. Column widths follow a condition in brackets:
`falls x > 0 [0.7, 0.3]:`. `color-mode` is `"color"`, `"greyscale"` or `"bw"`.

<!-- bild: structogram width=12cm -->
````typst
#import "@preview/computo:0.1.0": *

#structogram(lang: "de", ```
eingabe("Zahl n")
ergebnis = 1
wiederhole für i = 1 bis n:
    ergebnis = ergebnis * i
falls ergebnis > 100 [0.6, 0.4]:
    ausgabe("groß")
sonst:
    ausgabe(ergebnis)
```)
````

![A structogram with input, a counting loop and a branch](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/structogram.png)

## ER diagrams

ER diagrams in Chen notation are drawn on a `cetz.canvas`: `er-entity`
(rectangle, `weak: true` for a double frame), `er-relationship` (diamond),
`er-attribute` (ellipse connected to `of`; `key: true` underlines,
`multi: true` doubles, `derived: true` dashes) and `er-link` with a
cardinality such as `"1"`, `"n"`, `"m"` or `"(0,*)"`. Lines end at the shapes.

<!-- bild: er -->
```typst
#import "@preview/computo:0.1.0": *

#cetz.canvas({
  er-entity((0, 0), "kunde", [Kunde])
  er-relationship((3.5, 0), "bestellt", [bestellt])
  er-entity((7, 0), "artikel", [Artikel])
  er-attribute((-1, 1.4), "knr", [KNr], of: "kunde", key: true)
  er-attribute((1, 1.4), "name", [Name], of: "kunde")
  er-attribute((3.5, 1.4), "datum", [Datum], of: "bestellt")
  er-attribute((6, 1.4), "anr", [ANr], of: "artikel", key: true)
  er-attribute((8, 1.4), "preis", [Preis], of: "artikel")
  er-link("kunde", "bestellt", cardinality: "n")
  er-link("bestellt", "artikel", cardinality: "m")
})
```

![An ER diagram: Kunde bestellt Artikel, n:m, with attributes](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/er.png)

## Turtle graphics and the IPO model

`turtle-grid` is the coordinate grid of a turtle program with the origin in the
middle; dots, a pen path and the turtle itself are given in turtle pixels.
`ipo-chain` draws the input–processing–output model (German EVA).

<!-- bild: turtle -->
```typst
#import "@preview/computo:0.1.0": *

#turtle-grid(
  dots: range(9).map(i => (-160 + 40 * i, 0, if calc.rem(i, 3) == 0 { 30 } else { 10 })),
  path: ((0, 0), (0, 120), (120, 120)),
  turtle: (120, 120, 0),
)

#ipo-chain(([Input], [keys: 3 + 4]), ([Processing], [add]), ([Output], [display: 7]))
```

![A turtle grid with dots, a pen path and the turtle; an IPO chain](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/turtle.png)

## Bits, number systems and logic

`bit-lamps` shows bits as lamps, `place-values` a place-value table in base 2,
8 or 16 (`blank: true` for exercises), `truth-table` a complete truth table
from Boolean functions (a heading alone gives an empty column). `gate` draws a
logic gate in DIN EN 60617 style inside a `cetz.canvas`; its anchors `in-1`,
`in-2`, … and `out` are used for wiring. The symbol sits in the centre of the box;
`blank: true` draws an empty dashed gate for exercises.

<!-- bild: binary -->
```typst
#import "@preview/computo:0.1.0": *

#bit-lamps("101101", digits: true)
#place-values(45, digits: 8)
#truth-table(("A", "B"), (("A ∧ B", (a, b) => a and b), ("A ∨ B", (a, b) => a or b), "Y"))

#cetz.canvas({
  import cetz.draw: *
  gate((0, 0), "and", name: "u")
  gate((3, -0.7), "nor", name: "n")
  line((-1, 0.35), "u.in-1")
  line((-1, -0.35), "u.in-2")
  line("u.out", (1.75, 0), (1.75, -0.35), "n.in-1")
  line((-1, -1.05), (1.75, -1.05), "n.in-2")
  line("n.out", (4.3, -0.7))
})
```

![Bit lamps, a place-value table, a truth table and a small circuit](https://raw.githubusercontent.com/openpatch/typst-computo/v0.1.0/docs/images/binary.png)

## Reference

| Function | Purpose |
| --- | --- |
| `code(body, lang:, line-numbers:, highlight:, …)` | one styled code block |
| `code-style(line-numbers:, highlight:, …)` | show rule for all code blocks |
| `class-box(name, attributes:, methods:, abstract:, stereotype:, width:)` | UML class |
| `object-box(name, class:, attributes:, width:)` | UML object |
| `member(body, static:, abstract:)` | one class member (underlined / italic) |
| `uml-inheritance(from, to)`, `uml-realization(from, to)` | CeTZ: generalization arrows |
| `uml-association(from, to, role:, multiplicity:, directed:, whole:)` | CeTZ: association, aggregation, composition |
| `pixel-grid(values, marks:, indices:, blank:, cell:, show-values:)` | 2D array as grey-scale image |
| `array-cells(values, indices:, highlight:, name:)` | 1D array |
| `spreadsheet(..rows, columns:, first-column:, start:, widths:)` | spreadsheet excerpt |
| `trace-table(variables, rows:, blank:, line-column:)` | trace table / desk check |
| `stack-diagram(items, top-label:, highlight:)` | stack (push order) |
| `queue-diagram(items, front-label:, back-label:, arrows:, highlight:)` | queue |
| `linked-list(items, pointers:, null-end:, highlight:)` | singly linked list |
| `binary-tree(tree, show-empty:, highlight:)` | binary tree |
| `search-tree(values)`, `preorder(t)`, `inorder(t)`, `postorder(t)` | build a BST, traverse a tree |
| `graph-diagram(nodes, edges, directed:, highlight-nodes:, highlight-edges:)` | graph |
| `adjacency-matrix(nodes, edges, directed:, empty:)` | adjacency matrix |
| `automaton(states:, transitions:, start:, accept:, loops:, highlight:)` | DFA / NFA |
| `automaton-table(...)` (same arguments) | transition table |
| `structogram(source, lang:, width:, color-mode:)` | Nassi-Shneiderman diagram from StruktoLab pseudocode or file |
| `er-entity`, `er-relationship`, `er-attribute`, `er-link` | CeTZ: ER diagram (Chen notation) |
| `flowchart(nodes, loop:, exit:, exit-label:)` with `fc-terminal`, `fc-process`, `fc-io`, `fc-decision`, `fc-blank` | flowchart |
| `flowchart-symbol(kind)` | one flowchart shape |
| `turtle-grid(extent:, step:, dots:, path:, turtle:)` | turtle coordinate grid |
| `ipo-chain(..stages)` | IPO model |
| `bit-lamps(pattern, digits:)` | bits as lamps |
| `place-values(number, base:, digits:, powers:, blank:)` | place-value table |
| `truth-table(inputs, outputs)` | truth table |
| `gate(pos, kind, name:, inputs:, size:, blank:)` | CeTZ: logic gate (`and`, `or`, `xor`, `not`, `nand`, `nor`, `xnor`, `buffer`), `blank: true` for an empty exercise gate |

Every parameter is documented in the source files (`src/*.typ`).

## License

MIT, see [LICENSE](LICENSE).
