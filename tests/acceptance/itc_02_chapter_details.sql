-- ITC-2: Each chapter shows its volume and number, its title and its reading time.
-- Rule: they match the chapter, and the reading time is its body words at 238 per minute.
-- Example: Vol 1 ch 5, Newton's Laws of Motion, 70 minutes.
{{ config(enabled=false) }}  -- until mart_topic_chapters is built
with words as (
    select m.chapter_key, sum(t.body_word_count) as body_words
    from {{ ref('stg_modules') }} m
    join {{ ref('stg_module_text') }} t using (module_key)
    where m.module_role in ('introduction', 'section')
    group by 1
)
select l.topic_slug, l.chapter_key, l.chapter_reference, l.chapter_title, l.reading_minutes,
       c.chapter_title as expected_title, round(w.body_words / 238.0, 1) as expected_minutes
from {{ ref('mart_topic_chapters') }} l
left join {{ ref('stg_chapters') }} c on c.chapter_key = l.chapter_key
left join {{ ref('book_registry') }} b on b.book_slug = c.book_slug
left join words w on w.chapter_key = l.chapter_key
where l.chapter_title is distinct from c.chapter_title
   or l.chapter_reference is distinct from b.volume_label || ' ch ' || c.chapter_number
   or l.reading_minutes is null
   or w.body_words is null
   or abs(l.reading_minutes - w.body_words / 238.0) > 1

union all
select topic_slug, chapter_key, chapter_reference, chapter_title, reading_minutes,
       'Newton''s Laws of Motion', 70
from {{ ref('mart_topic_chapters') }}
where chapter_key = 'university-physics-volume-1/ch5'
  and (chapter_title <> 'Newton''s Laws of Motion' or reading_minutes <> 70)
