-- CSP-4: The plan shows how many end-of-chapter exercises have answers in the answer key, out of the total
-- Fails if the count of exercises returned in the plan deviate from the count from the printed book.
-- Fails for Volume 2 Chapter 10 if 50 of 99 is not the result
with plans as (
    select chapter_key, count(*) as plans, min(book_slug) as book_slug,
           min(chapter_number) as chapter_number,
           min(answered_exercises) as answered_exercises,
	   min(end_of_chapter_exercises) as end_of_chapter_exercises
    from {{ ref('mart_chapter_study_plan') }}
    group by 1
)
select
    p.chapter_key				  as chapter_key,
    p.book_slug					  as book_slug,
    p.chapter_number  				  as chapter_number,
    p.end_of_chapter_exercises                    as end_of_chapter_exercises,
    p.answered_exercises                          as answered_exercises
from {{ ref('published_chapter_counts') }} c
full join plans p on p.chapter_number = c.chapter_number and p.book_slug = c.book_slug
where p.plans is distinct from 1
   or p.answered_exercises is distinct from c.solved_exercises
   or p.end_of_chapter_exercises is distinct from c.exercises
