// Labels and chapter lookups shared by every page. Chapters are ordered by their place in
// the course (course_chapter), but readers always see the printed reference: "Vol 2 §10.3".
// Volumes and chapter counts come from the data; nothing here assumes a particular course.

export const shorten = (s, n = 38) => (s.length > n ? s.slice(0, n - 1) + "…" : s);

// course chapter -> {title, volume, number, reference}, from sections.csv rows.
export function chapterIndex(sections) {
  const m = new Map();
  for (const d of sections) {
    if (!m.has(d.course_chapter)) {
      m.set(d.course_chapter, {title: d.chapter_title, volume: d.volume ?? "", number: d.chapter_number, reference: d.chapter_reference});
    }
  }
  return m;
}

// "Vol 2 ch 5: Electric Charges and Fields"
export const chapterName = (index, n) => `${index.get(n).reference}: ${index.get(n).title}`;

// Volume labels in reading order. A one-book course has a single, empty label.
export const volumesOf = (index) => [...new Set([...index.values()].map((c) => c.volume))];

// Metric rows per chapter, with the chapter's volume, printed number and name.
export const withChapters = (rows, index) => rows.map((d) => {
  const n = d.section__course_chapter_number;
  return {...d, chapter: n, name: chapterName(index, n), volume: index.get(n).volume, number: index.get(n).number};
});

// Axis labels for printed chapter numbers: every other one, so they fit side by side.
export const chapterTick = (n) => (n % 2 ? String(n) : "");

// Where prerequisite uses were defined, for stacked bars: three rows per input row.
export const prerequisiteSources = ["Same chapter", "Earlier chapter, same volume", "Earlier volume"];
export const bySource = (rows) => rows.flatMap((d) => [
  {...d, source: prerequisiteSources[0], value: d.prerequisite_concepts - d.prerequisite_concepts_earlier_chapters},
  {...d, source: prerequisiteSources[1], value: d.prerequisite_concepts_earlier_chapters - d.prerequisite_concepts_earlier_volumes},
  {...d, source: prerequisiteSources[2], value: d.prerequisite_concepts_earlier_volumes}
]);
