-- Every section of the course has exactly one primary topic, every section listed in
-- topic_sections exists in the book, and every topic has a primary section.
with sections as (
    select book_slug, chapter_number, section_number, module_title
    from {{ ref('stg_modules') }}
    where module_role = 'section'
),
topic_sections as (
    select * from {{ ref('topic_sections') }}
),
primary_topics as (
    select book_slug, chapter_number, section_number, count(*) as topics
    from topic_sections
    where is_primary
    group by 1, 2, 3
)
select s.book_slug, s.chapter_number, s.section_number, s.module_title as item,
       'section without exactly one primary topic' as reason
from sections s
left join primary_topics p using (book_slug, chapter_number, section_number)
where p.topics is distinct from 1

union all
select t.book_slug, t.chapter_number, t.section_number, t.topic_slug, 'section not in the book'
from topic_sections t
left join sections s using (book_slug, chapter_number, section_number)
where s.module_title is null

union all
select null, null, null, t.topic_slug, 'topic without a primary section'
from {{ ref('topics') }} t
where not exists (select 1 from topic_sections x where x.topic_slug = t.topic_slug and x.is_primary)
