# Chapters for a topic

Pick a topic you're teaching. The list shows the chapters that go with it, most relevant
first, with the reading time and the questions your students can check.

```js
const chapters = await FileAttachment("data/topic_chapters.csv").csv();
const topics = [...new Map(chapters.map((d) => [d.topic_slug, d.topic_name]))].map(([slug, name]) => ({slug, name}));
```

```js
const topic = view(Inputs.select(topics, {label: "Topic", width: 380, format: (d) => d.name, value: topics.find((d) => d.slug === "newtons-laws")}));
```

```js
const listed = chapters.filter((d) => d.topic_slug === topic.slug);
const first = listed.filter((d) => d.shown_first === "true");
const rest = listed.filter((d) => d.shown_first !== "true");
const why = {1: "Teaches it", 2: "Also covers it", 3: "Uses it"};
const questions = (d) => d.answered_questions === "0"
  ? "No answered questions on this topic"
  : html`<details><summary>${d.answered_questions} ${d.answered_questions === "1" ? "question" : "questions"}</summary>${d.question_numbers}</details>`;
const chapterTable = (rows) => html`<table>
  <thead><tr><th>Chapter</th><th>Why it's here</th><th>Key terms</th><th>Reading time</th><th>Questions with answers</th></tr></thead>
  <tbody>${rows.map((d) => html`<tr><td>${d.chapter_reference}: ${d.chapter_title}</td><td>${why[d.topic_group]}</td><td>${d.terms}</td><td>${d.reading_minutes} min</td><td>${questions(d)}</td></tr>`)}</tbody>
</table>`;
```

<div class="card">

```js
display(html`<h2>${topic.name}</h2>`);
display(chapterTable(first));
if (rest.length > 0) display(html`<details class="rest"><summary>See ${rest.length} more ${rest.length === 1 ? "chapter" : "chapters"}</summary>${chapterTable(rest)}</details>`);
```

</div>

**Why it's here.** "Teaches it" means a section is mainly about the topic. "Also covers it"
means a section covers it but is mainly about something else. "Uses it" means the chapter
only uses the topic's key terms, so chapters further down the list may just mention them.

**Questions** are the numbers printed at the end of the chapter, for questions with an answer
in the book's answer key. Select a count to see them. Some are matched by their wording, so a
question that doesn't name the idea can be missed.

Reading time is for the whole chapter at 238 words per minute. Terms are matched by spelling,
so a word with two meanings can bring in the wrong chapter. What this page has to do, and the
test behind each part, is in the
[acceptance criteria](https://github.com/alexkelley/openstax-analytics/blob/main/acceptance/instructor-topic-chapters.md).
