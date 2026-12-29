#import "../src/lib.typ": *
#set text(lang: "de")
#set page(width: 18cm, height: auto, margin: 1cm)
= Code
#code("let x = 1\nlet y = 2", lang: "rust", line-numbers: true, highlight: (2,))
= UML
#class-box("Platz", attributes: ("- reihe: int", "- belegt: boolean", member("- anzahl: int", static: true)), methods: ("+ buche(): boolean", member("+ preisInCent(): int", abstract: true)), abstract: true)
#object-box("e1", class: "Ereignis", attributes: ("id = 1", "kontext = \"Tür\""))
#cetz.canvas({
  import cetz.draw: *
  content((0, 0), class-box("Platz", attributes: ("- reihe: int",)), name: "a", anchor: "north")
  content((-2.5, -2.6), class-box("Standardplatz"), name: "b", anchor: "north")
  content((2.5, -2.6), class-box("Loge"), name: "c", anchor: "north")
  uml-inheritance("b.north", "a.south")
  uml-inheritance("c.north", "a.south")
  content((-7, 0), class-box("Kinosaal"), name: "k", anchor: "north-east")
  uml-association("k.east", "a.west", role: "plaetze", multiplicity: "*")
})
= Gitter
#pixel-grid(((50, 60, 200), (40, 210, 230), (30, 190, 40)), marks: ((1, 1), ((0, 1), blue)), indices: true)
#pixel-grid(((50, 60), (40, 210)), blank: true)
#array-cells((85, 50, 81, 101), highlight: (0, 2), name: "fit")
= Tabellen
#spreadsheet(([Artikel], [Preis], [Anzahl], [Summe]), ([Heft], [1,20 €], [3], [`=B2*C2`]))
#spreadsheet(([1], [2]), ([3], [4]), first-column: "E", start: 5)
#trace-table(("zahl", "schritte"), rows: ((12, 0), (6, 1)), blank: 3)
#trace-table(("i", "summe"), rows: ((3, 0, 0),), line-column: true, blank: 1)
= Liste
#linked-list(("Anna", "Ben", "Cem"), pointers: (head: 0, tail: 2), highlight: 2)
#linked-list(("Anna",), pointers: (head: 0, tail: 0))
#linked-list((), pointers: (head: 0, tail: 0))
= Flussdiagramm
#flowchart((fc-terminal[Start], fc-io[wiederhole 4-mal], fc-process[gehe 50 vor], fc-process[drehe 90°], fc-terminal[Ende]), loop: (from: 3, to: 1), exit: (from: 1, to: 4))
#flowchart-symbol("decision") #flowchart-symbol("io") #flowchart-symbol("terminal")
= Turtle
#turtle-grid(dots: range(5).map(i => (-160 + 80 * i, 0, if calc.even(i) { 30 } else { 10 })), path: ((0, 0), (80, 0), (80, 80)), turtle: (80, 80, 90))
= EVA
#ipo-chain(([Eingabe], [Tasten: 3 + 4]), ([Verarbeitung], [rechnen]), ([Ausgabe], [Display: 7]))
= Binär
#bit-lamps("1011", digits: true)
#place-values(45, digits: 8)
#place-values(255, base: 16, powers: true)
#place-values(none, digits: 4, blank: true)
#truth-table(("A", "B"), (("A ∧ B", (a, b) => a and b), ("A ∨ B", (a, b) => a or b), "Y"))
#cetz.canvas({
  import cetz.draw: *
  gate((0, 0), "and", name: "u")
  gate((0, -2), "nor", name: "o", inputs: 3)
  line((-1.2, 0.35), "u.in-1")
  line((-1.2, -0.35), "u.in-2")
  line("u.out", (1.6, 0))
  line("o.out", (1.6, -2))
})
