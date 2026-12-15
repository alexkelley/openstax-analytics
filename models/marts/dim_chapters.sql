select
    c.chapter_key,
    c.book_slug,
    c.chapter_number,
    c.chapter_title,
    c.unit_title
from {{ ref('stg_chapters') }} c
