#!/usr/bin/env python3
"""
Export dashboard data from the marts to dashboard/src/data/*.csv.

Only derived data goes out: counts, section titles and glossary term names. No body
text or definitions. Published output is derived from OpenStax content and carries its
CC BY-NC-SA 4.0 license (see LICENSE.md and the dashboard footer).
"""
import os
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "dashboard" / "src" / "data"

QUERIES = {
    "sections": """
        select m.section_key, m.course_chapter_number as course_chapter,
               r.book_order as volume, m.chapter_number, c.chapter_title,
               s.section_number, m.section_title, m.module_role, m.global_ordinal,
               m.reading_minutes, m.end_of_chapter_exercises, m.answered_exercises,
               m.check_understanding_items, m.figures, m.concepts_defined,
               m.prerequisite_concepts, m.prerequisite_concepts_earlier_chapters,
               m.concepts_used_before_definition
        from main.mart_section_metrics m
        join main_ref.book_registry r using (book_slug)
        join main.dim_chapters c using (chapter_key)
        join main.dim_sections s using (section_key)
        order by m.global_ordinal""",
    "prerequisites": """
        select ps.course_chapter_number as from_course_chapter,
               rp.book_order as from_volume, ps.chapter_number as from_chapter,
               ps.section_number as from_section, ps.section_title as from_title,
               ds.course_chapter_number as to_course_chapter,
               rd.book_order as to_volume, ds.chapter_number as to_chapter,
               ds.section_number as to_section, ds.section_title as to_title,
               p.shared_concepts, p.is_cross_chapter, p.concepts
        from main.mart_section_prerequisites p
        join main.dim_sections ps on ps.section_key = p.prerequisite_section_key
        join main.dim_sections ds on ds.section_key = p.dependent_section_key
        join main_ref.book_registry rp on rp.book_slug = ps.book_slug
        join main_ref.book_registry rd on rd.book_slug = ds.book_slug
        order by p.shared_concepts desc""",
    "concepts": """
        select c.term_display as term, s.course_chapter_number as defined_in_course_chapter,
               r.book_order as defined_in_volume,
               s.chapter_number as defined_in_chapter, s.section_number as defined_in_section, s.section_title as defined_in_title,
               c.books_defining, c.sections_using, c.total_mentions, c.term_word_count,
               c.has_symbols,
               coalesce(b.sections_before_definition, 0) as sections_before_definition
        from main.dim_concepts c
        join main.dim_sections s on s.section_key = c.defining_section_key
        join main_ref.book_registry r on r.book_slug = c.defining_book_slug
        left join (
            select concept_key, count(*) as sections_before_definition
            from main.fct_concept_usage where usage_relation = 'before_definition'
            group by 1
        ) b using (concept_key)
        order by c.sections_using desc, c.term_display""",
}


def main():
    db = os.environ.get("DUCKDB_PATH", str(ROOT / "openstax.duckdb"))
    OUT.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(db, read_only=True)
    for name, sql in QUERIES.items():
        path = OUT / f"{name}.csv"
        con.execute(f"copy ({sql}) to '{path}' (header, delimiter ',')")
        n = con.execute(f"select count(*) from ({sql})").fetchone()[0]
        print(f"{path.relative_to(ROOT)}: {n:,} rows")
    con.close()


if __name__ == "__main__":
    main()
