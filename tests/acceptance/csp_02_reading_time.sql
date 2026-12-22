-- CSP-2: The plan shows a rough time to read the whole chapter, without the exercises.
-- Rule: within a minute of the chapter's body words / 238, counted again from staging.
-- Example: Vol 2 Chapter 10 takes 69 to 73 minutes. Counting its exercises and summaries
-- by mistake would give about 100.
with words as (
    select m.chapter_key, sum(t.body_word_count) as body_words
    from {{ ref('stg_modules') }} m
    join {{ ref('stg_module_text') }} t using (module_key)
    where m.module_role in ('introduction', 'section')
    group by 1
)
select p.chapter_key, p.reading_minutes, w.body_words / 238.0 as expected_minutes,
       'not body words / 238' as reason
from {{ ref('mart_chapter_study_plan') }} p
left join words w using (chapter_key)
where p.reading_minutes is null or w.body_words is null
   or abs(p.reading_minutes - w.body_words / 238.0) > 1

union all

select chapter_key, reading_minutes, 71, 'example: expected 69 to 73 minutes'
from {{ ref('mart_chapter_study_plan') }}
where chapter_key = 'university-physics-volume-2/ch10'
  and reading_minutes not between 69 and 73
