-- Chapters, numbered both as printed (chapter_number, within a volume) and as one
-- course across the three volumes (course_chapter_number, 1–44 in reading order).
select
    c.chapter_key,
    c.book_slug,
    c.chapter_number,
    dense_rank() over (order by r.book_order, c.chapter_number) as course_chapter_number,
    c.chapter_title,
    c.unit_title
from {{ ref('stg_chapters') }} c
join {{ ref('book_registry') }} r using (book_slug)
