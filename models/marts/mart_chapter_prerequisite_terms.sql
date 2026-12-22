-- Chapter study plan, "review first" (CSP-3): up to 10 key terms from earlier chapters
-- that a chapter relies on. Terms used often in this chapter but not throughout the
-- course come first:
--   score = mentions in this chapter x ln((chapters in the course + 1) / chapters using the term)
-- A term used in every chapter scores close to 0, so everyday words sink without a word
-- list. (This is the TF-IDF idea from text search.)
with usage as (
    select u.*, s.chapter_key, s.course_slug
    from {{ ref('fct_concept_usage') }} u
    join {{ ref('dim_sections') }} s using (section_key)
),
course_size as (
    select course_slug, count(*) as chapters from {{ ref('dim_chapters') }} group by 1
),
spread as (
    select concept_key, count(distinct chapter_key) as chapters_using from usage group by 1
),
relied_on as (
    select chapter_key, course_slug, concept_key, sum(mention_count) as mentions
    from usage
    where usage_relation = 'after_definition' and is_cross_chapter
    group by 1, 2, 3
),
scored as (
    select r.*, s.chapters_using,
           r.mentions * ln((z.chapters + 1.0) / s.chapters_using) as score
    from relied_on r
    join spread s using (concept_key)
    join course_size z using (course_slug)
),
ranked as (
    select x.*, c.term_display, c.defining_section_key,
           row_number() over (partition by x.chapter_key
                              order by x.score desc, x.mentions desc, c.term_normalized) as term_rank
    from scored x
    join {{ ref('dim_concepts') }} c using (concept_key)
)
select
    r.chapter_key || '|' || r.concept_key         as chapter_term_key,
    r.chapter_key,
    r.concept_key,
    r.term_rank,
    r.term_display                                as term,
    d.section_reference                           as taught_in,
    d.section_title                               as taught_in_title,
    r.mentions,
    r.chapters_using
from ranked r
join {{ ref('dim_sections') }} d on d.section_key = r.defining_section_key
where r.term_rank <= 10
