-- CSP-4: The plan shows how many end-of-chapter exercises have answers in the answer key,
-- out of the total.
-- Rule: both counts match the printed book for every chapter. A chapter missing from the
-- plan, or from the printed counts, fails too.
-- Example: Vol 2 Chapter 10 is 50 of 99.
with plans as (
    select chapter_key, count(*) as plans, min(book_slug) as book_slug,
           min(chapter_number) as chapter_number,
           min(answered_exercises) as answered_exercises,
           min(end_of_chapter_exercises) as end_of_chapter_exercises
    from {{ ref('mart_chapter_study_plan') }}
    group by 1
)
select
    coalesce(p.book_slug, c.book_slug)            as book_slug,
    coalesce(p.chapter_number, c.chapter_number)  as chapter_number,
    p.answered_exercises                          as plan_answered,
    c.solved_exercises                            as book_answered,
    p.end_of_chapter_exercises                    as plan_total,
    c.exercises                                   as book_total
from {{ ref('published_chapter_counts') }} c
full join plans p on p.chapter_number = c.chapter_number and p.book_slug = c.book_slug
where p.plans is distinct from 1
   or p.answered_exercises is distinct from c.solved_exercises
   or p.end_of_chapter_exercises is distinct from c.exercises

union all

select book_slug, chapter_number, answered_exercises, 50, end_of_chapter_exercises, 99
from {{ ref('mart_chapter_study_plan') }}
where chapter_key = 'university-physics-volume-2/ch10'
  and (answered_exercises <> 50 or end_of_chapter_exercises <> 99)
