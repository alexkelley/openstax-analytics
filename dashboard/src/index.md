---
toc: false
---

# OpenStax Textbook Analytics

OpenStax *University Physics* read as **one course**: the three volumes' 44 chapters in
reading order (Vol 1 = chapters 1–17, Vol 2 = 18–33, Vol 3 = 34–44). Which sections depend
on concepts defined earlier, where terms appear before the course defines them, and how
practice is spread across chapters. Built with **dbt v2 + DuckDB** from the books' CNXML
source; every number on this page comes from the project's
[Semantic Layer](./about#metrics) metrics.

```js
import {chapterIndex, chapterName} from "./components/load.js";
const [course] = await FileAttachment("data/course_metrics.csv").csv({typed: true});
const chapters = await FileAttachment("data/chapter_metrics.csv").csv({typed: true});
const sections = await FileAttachment("data/sections.csv").csv({typed: true});
const index = chapterIndex(sections);
for (const d of chapters) d.chapter = d.section__course_chapter_number, d.name = chapterName(index, d.chapter);
const fmt = d3.format(",");
const pct = d3.format(".0%");
```

<div class="grid grid-cols-4">
  <div class="card">
    <h2>Course</h2>
    <span class="big">${chapters.length}</span> chapters
    <p>${fmt(course.sections)} sections · ${fmt(Math.round(course.reading_minutes / 60))} h of reading</p>
  </div>
  <div class="card">
    <h2>Practice</h2>
    <span class="big">${fmt(course.end_of_chapter_exercises)}</span> exercises
    <p>${pct(course.answer_coverage)} answered in the book · ${fmt(course.check_understanding_items)} Check Your Understanding items</p>
  </div>
  <div class="card">
    <h2>Concepts</h2>
    <span class="big">${fmt(course.concepts_defined)}</span> defined
    <p>${fmt(course.concepts_used_before_definition)} uses come before the definition</p>
  </div>
  <div class="card">
    <h2>Reach back</h2>
    <span class="big">${pct(course.earlier_chapter_prerequisite_share)}</span>
    <p>of ${fmt(course.prerequisite_concepts)} prerequisite concept uses rely on an earlier chapter</p>
  </div>
</div>

<div class="card">

## Reading time per chapter

```js
Plot.plot({
  width,
  height: 260,
  marginLeft: 50,
  x: {label: "Chapter", tickFormat: "d", interval: 1},
  y: {label: "Minutes", grid: true},
  marks: [
    Plot.barY(chapters, {x: "chapter", y: "reading_minutes", fill: "var(--theme-foreground-focus)",
      tip: {format: {x: false}}, channels: {Chapter: "name"}}),
    Plot.ruleY([0])
  ]
})
```

</div>

<div class="card">

## Prerequisite concepts per chapter, by where they were defined

Concept uses in each chapter that rely on a definition from an earlier section: earlier
in the same chapter, or in an earlier chapter.

```js
const stacked = chapters.flatMap((d) => [
  {chapter: d.chapter, name: d.name, source: "Same chapter", value: d.prerequisite_concepts - d.prerequisite_concepts_earlier_chapters},
  {chapter: d.chapter, name: d.name, source: "Earlier chapters", value: d.prerequisite_concepts_earlier_chapters}
]);
display(Plot.plot({
  width,
  height: 280,
  marginLeft: 50,
  color: {legend: true, domain: ["Same chapter", "Earlier chapters"]},
  x: {label: "Chapter", tickFormat: "d", interval: 1},
  y: {label: "Prerequisite concept uses", grid: true},
  marks: [
    Plot.barY(stacked, {x: "chapter", y: "value", fill: "source",
      tip: {format: {x: false}}, channels: {Chapter: "name"}}),
    Plot.ruleY([0])
  ]
}));
```

</div>

Pages: [Prerequisites](./prerequisites) · [Concepts](./concepts) ·
[Exercises](./exercises) · [Method & metrics](./about) ·
[dbt docs](./docs/) · [Source on GitHub](https://github.com/alexkelley/openstax-analytics)
