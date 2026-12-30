-- The chapters that go with each topic, and why:
--   1 teaches      a section mainly teaches the topic
--   2 also covers  a section covers it but mainly teaches another topic
--   3 uses         no section covers it, but the text uses its key terms
with covered as (
    select topic_slug, chapter_key, case when bool_or(is_primary) then 1 else 2 end as topic_group
    from {{ ref('int_topic_sections') }}
    group by 1, 2
),
used as (
    select topic_slug, chapter_key, sum(score) as relevance_score
    from {{ ref('int_topic_chapter_usage') }}
    group by 1, 2
)
select
    coalesce(u.topic_slug, c.topic_slug)          as topic_slug,
    coalesce(u.chapter_key, c.chapter_key)        as chapter_key,
    coalesce(c.topic_group, 3)                    as topic_group,
    coalesce(u.relevance_score, 0)                as relevance_score
from used u
full join covered c on c.topic_slug = u.topic_slug and c.chapter_key = u.chapter_key
