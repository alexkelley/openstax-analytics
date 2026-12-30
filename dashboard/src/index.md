---
toc: false
---

# OpenStax Physics Textbook Analytics

Plan what to study, or what to teach, from OpenStax's three-volume *University Physics*.

- **Students:** get a [study plan for any chapter](./study-plan).
- **Instructors:** find [the chapters that cover a topic](./topic-chapters).

I built the pipeline with **dbt v2 and DuckDB** from the books' CNXML source, and the site
with Observable Framework. For both features, I wrote the acceptance criteria first, then built
with Claude Code and tested against them. Every number on this page comes from the project's
[Semantic Layer](./about#metrics). New to dbt? See [what it is and how it's used here](./about#what-is-dbt-data-build-tool).

```js
import {bySource, chapterIndex, chapterTick, prerequisiteSources, volumesOf, withChapters} from "./components/load.js";
const [course] = await FileAttachment("data/course_metrics.csv").csv({typed: true});
const sections = await FileAttachment("data/sections.csv").csv({typed: true});
const index = chapterIndex(sections);
const chapters = withChapters(await FileAttachment("data/chapter_metrics.csv").csv({typed: true}), index);
const volumes = volumesOf(index);
const fmt = d3.format(",");
const pct = d3.format(".0%");
```

<div class="grid grid-cols-4">
  <div class="card">
    <h2>Course</h2>
    <span class="big">${chapters.length}</span> chapters in ${volumes.length} ${volumes.length === 1 ? "book" : "volumes"}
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
    <p>of ${fmt(course.prerequisite_concepts)} prerequisite concept uses rely on an earlier chapter · ${pct(course.earlier_volume_prerequisite_share)} on an earlier volume</p>
  </div>
</div>

<div class="card">

## Reading time per chapter

```js
Plot.plot({
  width,
  height: 260,
  marginLeft: 50,
  fx: {label: null, domain: volumes},
  x: {label: "Chapter", tickFormat: chapterTick},
  y: {label: "Minutes", grid: true},
  marks: [
    Plot.barY(chapters, {fx: "volume", x: "number", y: "reading_minutes", fill: "var(--theme-foreground-focus)",
      tip: {format: {x: false, fx: false}}, channels: {Chapter: "name"}}),
    Plot.ruleY([0])
  ]
})
```

</div>

<div class="card">

## Prerequisite concepts per chapter, by where they were defined

Concept uses in each chapter that rely on a definition from an earlier section: earlier
in the same chapter, in an earlier chapter of the same volume, or in an earlier volume.

```js
display(Plot.plot({
  width,
  height: 280,
  marginLeft: 50,
  color: {legend: true, domain: prerequisiteSources},
  fx: {label: null, domain: volumes},
  x: {label: "Chapter", tickFormat: chapterTick},
  y: {label: "Prerequisite concept uses", grid: true},
  marks: [
    Plot.barY(bySource(chapters), {fx: "volume", x: "number", y: "value", fill: "source",
      tip: {format: {x: false, fx: false}}, channels: {Chapter: "name"}}),
    Plot.ruleY([0])
  ]
}));
```

</div>

Pages: [Chapter study plan](./study-plan) · [Chapters for a topic](./topic-chapters) · [Prerequisites](./prerequisites) · [Concepts](./concepts) ·
[Exercises](./exercises) · [Method & metrics](./about) ·
[dbt docs](./docs/) · [Source on GitHub](https://github.com/alexkelley/openstax-analytics)
