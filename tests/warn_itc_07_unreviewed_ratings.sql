-- First-5 chapters of the rated topics that ITC-7 can't judge yet, because the rating is
-- missing or nobody has signed it (reviewed_by).
{{ config(severity='warn', enabled=false) }}  -- until mart_topic_chapters is built
select m.topic_slug, m.chapter_rank, m.chapter_reference, m.chapter_title, r.rating, r.reason
from {{ ref('mart_topic_chapters') }} m
join {{ ref('dim_chapters') }} c using (chapter_key)
left join {{ ref('topic_chapter_relevance') }} r
  on r.topic_slug = m.topic_slug and r.book_slug = c.book_slug
 and r.chapter_number = c.chapter_number
where m.chapter_rank <= 5
  and m.topic_slug in (select topic_slug from {{ ref('topic_chapter_relevance') }})
  and nullif(trim(r.reviewed_by), '') is null
