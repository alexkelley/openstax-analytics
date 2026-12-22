-- CSP-5: Up to 10 key terms taught in this chapter that later chapters rely on, those used
-- in the most later chapters first. Ties go to the term used more in those chapters.
-- The candidates are worked out again here from the usage facts, not read from the model.
with sections as (
    select section_key, chapter_key, course_chapter_number from {{ ref('dim_sections') }}
),
candidates as (
    select d.chapter_key, u.concept_key,
           count(distinct s.chapter_key) as later_chapters,
           sum(u.mention_count)          as later_mentions
    from {{ ref('fct_concept_usage') }} u
    join sections s on s.section_key = u.section_key
    join sections d on d.section_key = u.defining_section_key
    where s.course_chapter_number > d.course_chapter_number
    group by 1, 2
),
listed as (
    select * from {{ ref('mart_chapter_terms_used_later') }}
),
ranked as (
    select c.*, coalesce(l.term_rank, 999) as term_rank
    from candidates c
    left join listed l using (chapter_key, concept_key)
),
counts as (
    select p.chapter_key, p.terms_used_later_listed,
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
from counts where terms_used_later_listed is distinct from listed

union all
select l.chapter_key, l.term, 'not taught in this chapter, or not used in a later one'
from listed l
left join candidates c using (chapter_key, concept_key)
where c.concept_key is null

union all
select chapter_key, null, 'two terms share a rank'
from listed group by chapter_key, term_rank having count(*) > 1

union all
select distinct worse.chapter_key, k.term_display, 'ranked above a term used in more later chapters'
from ranked worse
join ranked better using (chapter_key)
join {{ ref('dim_concepts') }} k on k.concept_key = worse.concept_key
where worse.term_rank < better.term_rank
  and (better.later_chapters > worse.later_chapters
       or (better.later_chapters = worse.later_chapters and better.later_mentions > worse.later_mentions))

union all
select 'university-physics-volume-2/ch10', null, 'example: expected 7 terms, potential difference first'
from listed
where chapter_key = 'university-physics-volume-2/ch10'
having count(*) <> 7 or count(*) filter (where term = 'potential difference' and term_rank = 1) <> 1
