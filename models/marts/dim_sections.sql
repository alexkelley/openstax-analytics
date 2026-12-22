-- One row per teaching section (chapter introductions included). Reading time assumes
-- 238 words per minute, a common adult non-fiction average.
select
    s.section_key,
    s.course_slug,
    s.book_slug,
    s.volume_label,
    s.chapter_key,
    s.chapter_number,
    s.course_chapter_number,
    s.section_number,
    s.section_label,
    -- As printed: "Vol 2 §10.3", or "Vol 2 ch 10 intro" for a chapter introduction.
    coalesce(s.volume_label || ' ', '')
        || case when s.module_role = 'introduction' then 'ch ' || s.chapter_number || ' intro'
                else '§' || s.section_label end   as section_reference,
    s.section_title,
    s.module_role,
    s.book_ordinal,
    s.course_position,
    t.body_word_count,
    round(t.body_word_count / 238.0, 1)           as reading_minutes
from {{ ref('int_sections_ordered') }} s
left join {{ ref('stg_module_text') }} t on t.module_key = s.section_key
