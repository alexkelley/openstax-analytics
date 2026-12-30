export default {
  title: "OpenStax Physics Textbook Analytics",
  root: "src",
  output: "dist",
  pages: [
    {name: "Chapter study plan", path: "/study-plan"},
    {name: "Chapters for a topic", path: "/topic-chapters"},
    {name: "Prerequisites", path: "/prerequisites"},
    {name: "Concepts", path: "/concepts"},
    {name: "Exercises", path: "/exercises"},
    {name: "Method & metrics", path: "/about"}
  ],
  head: '<meta name="description" content="dbt + DuckDB analytics over the OpenStax University Physics source: prerequisites, concepts, exercises.">',
  footer:
    'Derived from <a href="https://openstax.org/details/books/university-physics-volume-1">OpenStax University Physics</a> Vols 1–3 (Rice University), ' +
    '<a href="https://creativecommons.org/licenses/by-nc-sa/4.0/">CC BY-NC-SA 4.0</a>; this derived data is shared under the same license. ' +
    'Not affiliated with OpenStax. · <a href="https://github.com/alexkelley/openstax-analytics">Source</a> · <a href="./docs/">dbt docs</a>',
  toc: true,
  pager: false
};
