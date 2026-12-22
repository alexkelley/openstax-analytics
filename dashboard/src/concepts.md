# Concepts

A **concept** is a glossary term, homed at its first definition in the course (its
volumes read in order). When a later volume defines the same term again ("kinetic energy"
in Vol 1 and Vol 2), it stays one concept. Data: `dim_concepts`, `fct_concept_usage`.

```js
const concepts = await FileAttachment("data/concepts.csv").csv({typed: true});
```

<div class="card">

## Used before the course defines them

Multi-word terms that appear in sections *before* their glossary definition. Single
words ("work", "order", "system") are left out here: they are also everyday words.

```js
const early = d3.sort(concepts.filter((d) => d.term_word_count > 1 && d.sections_before_definition > 0),
  (d) => -d.sections_before_definition).slice(0, 20);
display(Plot.plot({
  height: 480,
  marginLeft: 220,
  x: {label: "Sections using the term before its definition", grid: true},
  y: {label: null},
  marks: [
    Plot.barX(early, {y: "term", x: "sections_before_definition", sort: {y: "-x"},
      fill: "var(--theme-foreground-focus)",
      tip: true, channels: {"Defined in": "defined_in"}}),
    Plot.ruleX([0])
  ]
}));
```

</div>

<div class="card">

## Find a concept

```js
const search = view(Inputs.search(concepts, {placeholder: "Search concepts…"}));
```

```js
display(Inputs.table(search, {
  columns: ["term", "defined_in", "defined_in_title", "sections_using", "sections_before_definition"],
  header: {term: "Concept", defined_in: "Defined in", defined_in_title: "Section", sections_using: "Sections using", sections_before_definition: "Used before definition"},
  rows: 20
}));
```

</div>
