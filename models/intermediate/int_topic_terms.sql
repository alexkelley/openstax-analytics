-- The key terms of each topic: those first defined in a section that mainly teaches it.
--   weight    = ln((chapters in the course + 1) / chapters using the term), as in CSP-3, so
--               a term used in nearly every chapter counts for almost nothing
--   is_common = used in more than half of the course's chapters ("force"); too general to
--               show that a question is on the topic
with course_size as (
    select course_slug, count(*) as chapters from {{ ref('dim_chapters') }} group by 1
),
spread as (
    select u.concept_key, count(distinct s.chapter_key) as chapters_using
    from {{ ref('fct_concept_usage') }} u
    join {{ ref('dim_sections') }} s using (section_key)
    group by 1
)
select
    t.topic_slug,
    c.concept_key,
    c.term_display,
    c.term_normalized,
    c.match_term,
    c.is_case_sensitive,
    p.chapters_using,
    ln((z.chapters + 1.0) / p.chapters_using)     as weight,
    p.chapters_using > z.chapters / 2.0           as is_common
from {{ ref('int_topic_sections') }} t
join {{ ref('int_concepts') }} c on c.defining_section_key = t.section_key
join spread p using (concept_key)
join course_size z on z.course_slug = t.course_slug
where t.is_primary
