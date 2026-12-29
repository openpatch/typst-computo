#import "../src/lib.typ": *
#set text(lang: "de")
#set page(width: 18cm, height: auto, margin: 1cm)
= Stapel und Schlange
#grid(columns: 3, gutter: 1.5em,
  stack-diagram(("A", "B", "C"), highlight: 2),
  stack-diagram(()),
  queue-diagram(("Anna", "Ben", "Cem"), arrows: true, back-label: "tail"),
)
#queue-diagram(("X",), back-label: "back")
#queue-diagram(())
= Binärbaum
#binary-tree(("+", ("*", 3, 4), 5), highlight: ("*",))
#let t = search-tree((8, 3, 10, 1, 6, 14, 4, 7))
#binary-tree(t)
#binary-tree(search-tree((5, 3, 8)), show-empty: true)
Preorder: #preorder(t).map(str).join(", ") \
Inorder: #inorder(t).map(str).join(", ") \
Postorder: #postorder(t).map(str).join(", ")
#assert.eq(inorder(t), (1, 3, 4, 6, 7, 8, 10, 14))
#assert.eq(preorder(t), (8, 3, 1, 6, 4, 7, 10, 14))
#assert.eq(postorder(t), (1, 4, 7, 6, 3, 14, 10, 8))
= Graph
#let knoten = (A: (0, 0), B: (2.5, 0.8), C: (2.5, -1), D: (5, 0))
#let kanten = (("A", "B", 4), ("A", "C", 2), ("B", "D", 5), ("C", "D", 8), ("B", "C", 1))
#graph-diagram(knoten, kanten, highlight-edges: (("A", "C"), ("C", "B"), ("B", "D")), highlight-nodes: ("A",))
#graph-diagram(knoten, (("A", "B"), ("B", "A"), ("B", "D"), ("C", "C"), ("A", "C")), directed: true)
#adjacency-matrix(knoten, kanten)
= Automat
#let a = (
  states: (q0: (0, 0), q1: (2.5, 0), q2: (5, 0)),
  transitions: (("q0", "q0", "b"), ("q0", "q1", "a"), ("q1", "q2", "b"),
                ("q2", "q1", "a"), ("q1", "q1", "a"), ("q2", "q0", "b")),
  start: "q0", accept: ("q2",),
)
#automaton(..a)
#automaton-table(..a)
#let n = (states: (s0: (0, 0), s1: (2.5, 0), s2: (5, 0)),
  transitions: (("s0", "s0", "a, b"), ("s0", "s1", "a"), ("s1", "s2", "b"), ("s1", "s2", "ε")),
  start: "s0", accept: ("s2",), loops: (s0: -90deg))
#automaton(..n)
#automaton-table(..n)
= ER
#cetz.canvas({
  er-entity((0, 0), "kunde", [Kunde])
  er-relationship((3.5, 0), "bestellt", [bestellt])
  er-entity((7, 0), "artikel", [Artikel])
  er-attribute((-1, 1.4), "knr", [KNr], of: "kunde", key: true)
  er-attribute((1, 1.4), "kname", [Name], of: "kunde")
  er-attribute((3.5, 1.4), "datum", [Datum], of: "bestellt")
  er-attribute((7, 1.4), "anr", [ANr], of: "artikel", key: true)
  er-attribute((7, -1.4), "farben", [Farbe], of: "artikel", multi: true)
  er-link("kunde", "bestellt", cardinality: "n")
  er-link("bestellt", "artikel", cardinality: "m")
})
= Struktogramm
#structogram(```
eingabe("Zahl n")
ergebnis = 1
wiederhole für i = 1 bis n:
    ergebnis = ergebnis * i
falls ergebnis > 100 [0.6, 0.4]:
    ausgabe("groß")
sonst:
    ausgabe(ergebnis)
wiederhole:
    x = x - 1
solange x > 0
unterscheide farbe:
    fall "rot":
        anhalten
    fall "grün":
        fahren
    sonst:
        warten
```, width: 11cm)
#structogram(```
function fak(n):
    if n <= 1:
        output(1)
    else:
        output(n * fak(n - 1))
try:
    repeat while x > 0:
        x = x - 1
catch Exception e:
    output("Fehler")
```, lang: "en", width: 11cm, color-mode: "bw")
#structogram((type: "InsertNode", followElement: (type: "TaskNode", text: "x = 42", followElement: (type: "InsertNode", followElement: none))), width: 6cm, color-mode: "greyscale")
