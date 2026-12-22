-- Chapters, with the reference a reader sees (chapter_reference, "Vol 2 ch 10") and the
-- chapter's place in its course (course_chapter_number), which is for ordering only.
select
    c.chapter_key,
    r.course_slug,
    c.book_slug,
    r.volume_label,
    c.chapter_number,
    coalesce(r.volume_label || ' ', '') || 'ch ' || c.chapter_number as chapter_reference,
    dense_rank() over (partition by r.course_slug
                       order by r.book_order, c.chapter_number) as course_chapter_number,
    c.chapter_title,
    c.unit_title
from {{ ref('stg_chapters') }} c
join {{ ref('book_registry') }} r using (book_slug)
