-- ITC-7: The chapters shown are relevant, measured against ratings made by people.
-- Pass mark:
--   1. no "not relevant" chapter in any topic's first 3
--   2. at most one in any topic's first 5
--   3. at least 90% of all the first-5 chapters are relevant or partly relevant
-- Only ratings with reviewed_by filled in count. warn_itc_07_unreviewed_ratings lists the
-- first-5 chapters this test can't judge yet.
{{ config(enabled=false) }}  -- until mart_topic_chapters is built
with rated as (
    select m.topic_slug, m.chapter_rank, r.rating
    from {{ ref('mart_topic_chapters') }} m
    join {{ ref('dim_chapters') }} c using (chapter_key)
    join {{ ref('topic_chapter_relevance') }} r
      on r.topic_slug = m.topic_slug and r.book_slug = c.book_slug
     and r.chapter_number = c.chapter_number
    where m.chapter_rank <= 5
      and nullif(trim(r.reviewed_by), '') is not null
)
select topic_slug, 'not relevant in the first 3' as problem, count(*) as chapters
from rated
where rating = 'not' and chapter_rank <= 3
group by 1

union all
select topic_slug, 'more than one not relevant in the first 5', count(*)
from rated
where rating = 'not'
group by 1
having count(*) > 1

union all
select 'all rated topics', 'under 90% relevant or partly relevant', count(*)
from rated
having count(*) > 0
   and sum(case when rating in ('relevant', 'partly') then 1 else 0 end) < 0.9 * count(*)
