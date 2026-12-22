-- Where each concept is used (matched on match_term): one row per concept and section whose body text contains
-- the term (whole words, case-insensitive, simple plural allowed). A cheap substring
-- check runs first; a concept is only looked for in its own course; the regex only counts matches where the substring is present.
with concepts as (
    select concept_key, course_slug, match_term,
           '\b' || regexp_escape(match_term) || '(s|es)?\b' as pattern
    from {{ ref('int_concepts') }}
),
texts as (
    select t.module_key as section_key, s.course_slug, t.body_text_lower
    from {{ ref('stg_module_text') }} t
    join {{ ref('int_sections_ordered') }} s on s.section_key = t.module_key
),
candidates as (
    select c.concept_key, x.section_key,
           array_length(regexp_extract_all(x.body_text_lower, c.pattern)) as mention_count
    from concepts c
    join texts x on x.course_slug = c.course_slug
                and contains(x.body_text_lower, c.match_term)
)
select * from candidates
where mention_count > 0
