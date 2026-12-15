-- One row per teaching section (chapter introductions included). Reading time assumes
-- 238 words per minute, a common adult non-fiction average.
select
    s.section_key,
    s.book_slug,
    s.chapter_key,
    s.chapter_number,
    s.course_chapter_number,
    s.section_number,
    s.section_label,
    s.section_title,
    s.module_role,
    s.book_ordinal,
    s.global_ordinal,
    t.body_word_count,
    round(t.body_word_count / 238.0, 1)           as reading_minutes
from {{ ref('int_sections_ordered') }} s
left join {{ ref('stg_module_text') }} t on t.module_key = s.section_key
