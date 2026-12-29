// computo — building blocks for computer science teaching materials:
// code listings, UML class and object diagrams, ER diagrams, arrays and
// grey-scale images, spreadsheets, trace tables, stacks, queues, linked
// lists, binary trees, graphs, finite automata, flowcharts, structograms,
// turtle grids, the IPO model, bits, number systems and logic gates.
//
// Only the names below are public; helpers stay private in their files.

#import "@preview/cetz:0.5.2"
#import "code.typ": accent, accent-light, accent-dark, code, code-style
#import "uml.typ": member, class-box, object-box, uml-inheritance, uml-realization, uml-association
#import "er.typ": er-entity, er-relationship, er-attribute, er-link
#import "grids.typ": pixel-grid, array-cells
#import "tables.typ": spreadsheet, trace-table
#import "structures.typ": stack-diagram, queue-diagram, binary-tree, search-tree, preorder, inorder, postorder
#import "graphs.typ": graph-diagram, adjacency-matrix, automaton, automaton-table
#import "diagrams.typ": linked-list, flowchart, flowchart-symbol, fc-terminal, fc-process, fc-io, fc-decision, fc-blank, turtle-grid, ipo-chain
#import "structogram.typ": structogram
#import "binary.typ": bit-lamps, place-values, gate, truth-table
