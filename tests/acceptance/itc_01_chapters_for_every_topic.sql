-- ITC-1: An instructor can pick any topic and get at least one chapter. No chapter is
-- listed twice, and every chapter listed exists.
{{ config(enabled=false) }}  -- until mart_topic_chapters is built
select t.topic_slug, null as chapter_key, 'topic returns no chapters' as problem
from {{ ref('topics') }} t
where not exists (select 1 from {{ ref('mart_topic_chapters') }} m where m.topic_slug = t.topic_slug)

union all
select topic_slug, chapter_key, 'chapter listed more than once'
from {{ ref('mart_topic_chapters') }}
group by 1, 2
having count(*) > 1

union all
select m.topic_slug, m.chapter_key, 'topic or chapter does not exist'
from {{ ref('mart_topic_chapters') }} m
left join {{ ref('topics') }} t using (topic_slug)
left join {{ ref('stg_chapters') }} c on c.chapter_key = m.chapter_key
where t.topic_name is null or c.chapter_title is null
