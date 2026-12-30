-- The sections that teach each topic, with their keys. is_primary = false marks a section
-- that also covers the topic but mainly teaches another one.
select
    t.topic_slug,
    p.course_slug,
    m.module_key                                  as section_key,
    m.chapter_key,
    t.is_primary
from {{ ref('topic_sections') }} t
join {{ ref('topics') }} p using (topic_slug)
join {{ ref('stg_modules') }} m using (book_slug, chapter_number, section_number)
