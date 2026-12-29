// computo's pseudocode parser must give the same structure as StruktoLab's own
// parser. trees.json is produced by tests/struktolab/trees.mjs from the
// examples in beispiele.json.
#import "../src/structogram.typ": _parse, _tokenize, _from-tree, _keywords

#let examples = json("struktolab/beispiele.json")
#let trees = json("struktolab/trees.json")
#for lang in ("de", "en") {
  for (i, source) in examples.at(lang).enumerate() {
    let ours = _parse(_tokenize(source), _keywords.at(lang))
    let theirs = _from-tree(trees.at(lang).at(i))
    assert.eq(ours, theirs, message: lang + " example " + str(i) + " differs from StruktoLab")
  }
}
#let n = examples.de.len() + examples.en.len()
#n pseudocode examples parsed like StruktoLab.
