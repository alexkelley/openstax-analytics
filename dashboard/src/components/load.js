// The three volumes are read as one course: chapters 1–44 in reading order
// (Vol 1 = 1–17, Vol 2 = 18–33, Vol 3 = 34–44). Labels shared by every page.

// Course section label: "37.4", or "37 intro" for a chapter introduction.
export const courseSection = (courseChapter, sectionNumber) =>
  sectionNumber === 0 ? `${courseChapter} intro` : `${courseChapter}.${sectionNumber}`;

// Where it is in the printed books, for tooltips: "Vol 3 §6.4".
export const printedSection = (volume, chapter, sectionNumber) =>
  sectionNumber === 0 ? `Vol ${volume} ch ${chapter} intro` : `Vol ${volume} §${chapter}.${sectionNumber}`;

export const shorten = (s, n = 38) => (s.length > n ? s.slice(0, n - 1) + "…" : s);

// course chapter -> {title, volume, chapter}, from sections.csv rows.
export function chapterIndex(sections) {
  const m = new Map();
  for (const d of sections) {
    if (!m.has(d.course_chapter)) m.set(d.course_chapter, {title: d.chapter_title, volume: d.volume, chapter: d.chapter_number});
  }
  return m;
}

// "Ch 22: Electric Charges and Fields (Vol 2 ch 5)"
export const chapterName = (index, n) => {
  const c = index.get(n);
  return `Ch ${n}: ${c.title} (Vol ${c.volume} ch ${c.chapter})`;
};
