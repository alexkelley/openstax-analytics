-- Chapter study plan: one row per chapter (CSP-1) with reading time (CSP-2) and practice
-- (CSP-4). Its two term lists are mart_chapter_prerequisite_terms (CSP-3) and
-- mart_chapter_terms_used_later (CSP-5); the counts here say when a list is empty.
-- What the plan has to do: acceptance/chapter-study-plan.md.
with sections as (
    select
        chapter_key,
        round(sum(reading_minutes))::integer      as reading_minutes,
        sum(end_of_chapter_exercises)::integer    as end_of_chapter_exercises,
        sum(answered_exercises)::integer          as answered_exercises
    from {{ ref('mart_section_metrics') }}
    group by 1
),
prerequisites as (
    select chapter_key, count(*) as terms from {{ ref('mart_chapter_prerequisite_terms') }} group by 1
),
used_later as (
    select chapter_key, count(*) as terms from {{ ref('mart_chapter_terms_used_later') }} group by 1
)
select
    c.chapter_key,
    c.course_slug,
    c.book_slug,
    c.volume_label,
    c.chapter_number,
    c.chapter_reference,
    c.chapter_title,
    c.course_chapter_number,
    s.reading_minutes,
    s.end_of_chapter_exercises,
    s.answered_exercises,
    coalesce(p.terms, 0)                          as prerequisite_terms_listed,
    coalesce(l.terms, 0)                          as terms_used_later_listed
from {{ ref('dim_chapters') }} c
left join sections s using (chapter_key)
left join prerequisites p using (chapter_key)
left join used_later l using (chapter_key)
