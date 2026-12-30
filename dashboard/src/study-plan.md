# Chapter study plan

Pick the chapter you're about to start. The plan shows what to review first, how long the
reading takes, how much practice you can check, and what's worth learning well.

```js
const plans = await FileAttachment("data/study_plans.csv").csv({typed: true});
const terms = await FileAttachment("data/study_plan_terms.csv").csv({typed: true});
```

```js
const plan = view(Inputs.select(plans, {label: "Chapter", width: 380, format: (d) => `${d.chapter_reference}: ${d.chapter_title}`}));
```

```js
const reviewFirst = terms.filter((d) => d.chapter_key === plan.chapter_key && d.list === "review_first");
const learnWell = terms.filter((d) => d.chapter_key === plan.chapter_key && d.list === "learn_well");
const termTable = (rows, count, countLabel) => html`<table>
  <thead><tr><th>Term</th><th>Taught in</th><th>${countLabel}</th></tr></thead>
  <tbody>${rows.map((d) => html`<tr><td>${d.term}</td><td>${d.taught_in} ${d.taught_in_title}</td><td>${d[count]}</td></tr>`)}</tbody>
</table>`;
```

<div class="grid grid-cols-2">
  <div class="card">
    <h2>Reading time</h2>
    <span class="big">About ${plan.reading_minutes}</span> minutes
    <p>For the whole chapter at 238 words per minute. Exercises aren't included, and studying usually takes longer than reading.</p>
  </div>
  <div class="card">
    <h2>Practice you can check</h2>
    <span class="big">${plan.answered_exercises}</span> of ${plan.end_of_chapter_exercises} exercises
    <p>End-of-chapter exercises with an answer in the book's answer key.</p>
  </div>
</div>

<div class="card">

## Review first

Key terms from earlier chapters that this chapter relies on, most useful first.

```js
display(plan.prerequisite_terms_listed === 0
  ? html`<p><b>No earlier concepts needed.</b> This chapter doesn't rely on key terms from an earlier chapter.</p>`
  : termTable(reviewFirst, "mentions", "Uses in this chapter"));
```

</div>

<div class="card">

## Worth learning well

Key terms taught in this chapter that later chapters rely on, most widely used first.

```js
display(plan.terms_used_later_listed === 0
  ? html`<p><b>Nothing carries forward.</b> No later chapter relies on key terms taught in this one.</p>`
  : termTable(learnWell, "later_chapters_using", "Later chapters using it"));
```

</div>

Terms are matched by spelling, so a word with two meanings can point to the wrong section:
"node" in a circuit isn't the "node" of a standing wave. What this page has to do, and the
test behind each part, is in the
[acceptance criteria](https://github.com/alexkelley/openstax-analytics/blob/main/acceptance/chapter-study-plan.md).
