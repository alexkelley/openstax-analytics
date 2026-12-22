-- CSP-3: Up to 10 key terms from earlier chapters that this chapter relies on. Terms used
-- often here but not throughout the course come first, and each shows where it was taught.
-- The candidates are worked out again here from the usage facts, not read from the model.
-- The order is checked as the criterion states it, not by repeating the model's formula:
-- a term must not be beaten by one that is used less here AND in more chapters.
with sections as (
    select section_key, chapter_key, course_slug, course_chapter_number from {{ ref('dim_sections') }}
),
uses as (
    select u.concept_key, s.chapter_key, s.course_chapter_number,
           d.course_chapter_number as taught_chapter, u.mention_count
    from {{ ref('fct_concept_usage') }} u
    join sections s on s.section_key = u.section_key
    join sections d on d.section_key = u.defining_section_key
),
spread as (
    select concept_key, count(distinct chapter_key) as chapters_using from uses group by 1
),
candidates as (
    select chapter_key, concept_key, sum(mention_count) as mentions
    from uses
    where taught_chapter < course_chapter_number
    group by 1, 2
),
listed as (
    select * from {{ ref('mart_chapter_prerequisite_terms') }}
),
ranked as (
    select c.chapter_key, c.concept_key, c.mentions, s.chapters_using,
           coalesce(l.term_rank, 999) as term_rank
    from candidates c
    join spread s using (concept_key)
    left join listed l using (chapter_key, concept_key)
),
counts as (
    select p.chapter_key, p.prerequisite_terms_listed,
           (select count(*) from listed l where l.chapter_key = p.chapter_key)     as listed,
           (select count(*) from candidates c where c.chapter_key = p.chapter_key) as candidates
    from {{ ref('mart_chapter_study_plan') }} p
)
select chapter_key, null as term, 'more than 10 terms' as reason
from counts where listed > 10

union all
select chapter_key, null, 'terms missing: fewer than 10 listed, but more were available'
from counts where listed < least(10, candidates)

union all
-- The page shows "none" when this count is 0, so it has to be right.
select chapter_key, null, 'count on the plan does not match the list'
from counts where prerequisite_terms_listed is distinct from listed

union all
select l.chapter_key, l.term, 'not taught in an earlier chapter'
from listed l
left join candidates c using (chapter_key, concept_key)
where c.concept_key is null

union all
select l.chapter_key, l.term, 'does not say where it was taught'
from listed l
left join {{ ref('dim_concepts') }} k using (concept_key)
left join {{ ref('dim_sections') }} s on s.section_key = k.defining_section_key
where l.taught_in is null or l.taught_in is distinct from s.section_reference

union all
select chapter_key, null, 'two terms share a rank'
from listed group by chapter_key, term_rank having count(*) > 1

union all
select distinct worse.chapter_key, k.term_display, 'ranked above a term used more here and in fewer chapters'
from ranked worse
join ranked better using (chapter_key)
join {{ ref('dim_concepts') }} k on k.concept_key = worse.concept_key
where worse.term_rank < better.term_rank
  and better.mentions >= worse.mentions
  and better.chapters_using <= worse.chapters_using
  and (better.mentions > worse.mentions or better.chapters_using < worse.chapters_using)

union all
select 'university-physics-volume-2/ch10', term, 'example: everyday word listed'
from listed
where chapter_key = 'university-physics-volume-2/ch10' and term in ('law', 'second')

union all
select 'university-physics-volume-2/ch10', null, 'example: expected 10 terms, with voltage and circuit'
from listed
where chapter_key = 'university-physics-volume-2/ch10'
having count(*) <> 10 or count(*) filter (where term in ('voltage', 'circuit')) <> 2
