-- CSP-1: A student can select any chapter in the course and get a plan.
-- Fails for a chapter with no plan or more than one, a plan for a chapter that doesn't
-- exist, or a plan carrying another chapter's title or number.
with plans as (
    select chapter_key, count(*) as plans, min(chapter_number) as chapter_number,
           min(chapter_title) as chapter_title
    from {{ ref('mart_chapter_study_plan') }}
    group by 1
)
select
    coalesce(c.chapter_key, p.chapter_key)        as chapter_key,
    coalesce(p.plans, 0)                          as plans,
    c.chapter_title                               as expected_title,
    p.chapter_title                               as plan_title
from {{ ref('stg_chapters') }} c
full join plans p on p.chapter_key = c.chapter_key
where p.plans is distinct from 1
   or p.chapter_title is distinct from c.chapter_title
   or p.chapter_number is distinct from c.chapter_number
