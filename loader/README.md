# Loader (phase 1)

Python that clones the OpenStax source repos listed in `seeds/book_registry.csv`, at
the commit pinned there, parses the
CNXML collections and modules, and loads raw tables (books, chapters, modules, glossary
terms, exercises, figures, cross-references) into DuckDB or Snowflake.

Book text is loaded at run time and never committed to this repo (see LICENSE.md).
