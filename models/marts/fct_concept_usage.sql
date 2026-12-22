-- One row per concept and section that uses it, classified against the concept's first
-- definition in reading order:
--   defining           the section whose glossary first defines the concept
--   after_definition   used after it was defined (the normal case)
--   before_definition  used before the book defines it (informal use, or a
--                      prerequisite the reader meets early)
-- is_cross_chapter: the use is in a different chapter from the definition (for an
-- after_definition use, an earlier chapter of the course). is_cross_book: likewise for
-- the volume.
with usage as (
    select * from {{ ref('int_concept_usage') }}
),
concepts as (
    select * from {{ ref('int_concepts') }}
),
sections as (
    select * from {{ ref('int_sections_ordered') }}
)
select
    u.concept_key || '|' || u.section_key         as concept_usage_key,
    u.concept_key,
    u.section_key,
    s.book_slug                                   as using_book_slug,
    c.defining_section_key,
    c.defining_book_slug,
    u.mention_count,
    case
        when u.section_key = c.defining_section_key then 'defining'
        when s.course_position > c.defining_course_position then 'after_definition'
        else 'before_definition'
    end                                           as usage_relation,
    s.chapter_key <> d.chapter_key                as is_cross_chapter,
    s.book_slug <> c.defining_book_slug           as is_cross_book
from usage u
join concepts c using (concept_key)
join sections s using (section_key)
join sections d on d.section_key = c.defining_section_key
