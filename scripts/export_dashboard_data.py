#!/usr/bin/env python3
"""
Export dashboard data from the marts to dashboard/src/data/*.csv.

Only derived data goes out: counts, section titles and glossary term names. No body
text or definitions. The site shows one course, set by COURSE. Published output is derived from OpenStax content and carries its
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
               m.volume_label as volume, m.chapter_number, c.chapter_reference, c.chapter_title,
               m.section_reference, m.section_title, m.module_role, m.course_position,
               m.reading_minutes, m.end_of_chapter_exercises, m.answered_exercises,
               m.check_understanding_items, m.figures, m.concepts_defined,
               m.prerequisite_concepts, m.prerequisite_concepts_earlier_chapters,
               m.prerequisite_concepts_earlier_volumes,
               m.concepts_used_before_definition
        from main.mart_section_metrics m
        join main.dim_chapters c using (chapter_key)
        where m.course_slug = '{course}'
        order by m.course_position""",
    "prerequisites": """
        select ps.course_chapter_number as from_course_chapter,
               ps.section_reference as from_section, ps.section_title as from_title,
               ds.course_chapter_number as to_course_chapter,
               ds.volume_label as to_volume,
               ds.section_reference as to_section, ds.section_title as to_title,
               p.shared_concepts, p.is_cross_chapter, p.is_cross_book, p.concepts
        from main.mart_section_prerequisites p
        join main.dim_sections ps on ps.section_key = p.prerequisite_section_key
        join main.dim_sections ds on ds.section_key = p.dependent_section_key
        where ds.course_slug = '{course}'
        order by p.shared_concepts desc, ps.course_position, ds.course_position""",
    "concepts": """
        select c.term_display as term, s.volume_label as defined_in_volume,
               s.section_reference as defined_in, s.section_title as defined_in_title,
               c.books_defining, c.sections_using, c.total_mentions, c.term_word_count,
               c.has_symbols,
               coalesce(b.sections_before_definition, 0) as sections_before_definition
        from main.dim_concepts c
        join main.dim_sections s on s.section_key = c.defining_section_key
        left join (
            select concept_key, count(*) as sections_before_definition
            from main.fct_concept_usage where usage_relation = 'before_definition'
            group by 1
        ) b using (concept_key)
        where c.course_slug = '{course}'
        order by c.sections_using desc, c.term_display""",
    "study_plans": """
        select chapter_key, chapter_reference, chapter_title, reading_minutes,
               end_of_chapter_exercises, answered_exercises,
               prerequisite_terms_listed, terms_used_later_listed
        from main.mart_chapter_study_plan
        where course_slug = '{course}'
        order by course_chapter_number""",
    "study_plan_terms": """
        select t.*
        from (
            select chapter_key, 'review_first' as list, term_rank, term, taught_in,
                   taught_in_title, mentions, null as later_chapters_using
            from main.mart_chapter_prerequisite_terms
            union all
            select chapter_key, 'learn_well', term_rank, term, taught_in,
                   taught_in_title, null, later_chapters_using
            from main.mart_chapter_terms_used_later
        ) t
        join main.dim_chapters c using (chapter_key)
        where c.course_slug = '{course}'
        order by c.course_chapter_number, t.list desc, t.term_rank""",
}


def main():
    db = os.environ.get("DUCKDB_PATH", str(ROOT / "openstax.duckdb"))
    course = os.environ.get("COURSE", "university-physics")
    OUT.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(db, read_only=True)
    known = [r[0] for r in con.execute("select course_slug from main_ref.courses").fetchall()]
    if course not in known:
        raise SystemExit(f"COURSE={course!r} is not in seeds/courses.csv (known: {', '.join(known)})")
    for name, template in QUERIES.items():
        sql = template.format(course=course)
        path = OUT / f"{name}.csv"
        con.execute(f"copy ({sql}) to '{path}' (header, delimiter ',')")
        n = con.execute(f"select count(*) from ({sql})").fetchone()[0]
        print(f"{path.relative_to(ROOT)}: {n:,} rows")
    con.close()


if __name__ == "__main__":
    main()
