select
    book_slug || '/ch' || chapter_number          as chapter_key,
    book_slug,
    chapter_number::integer                       as chapter_number,
    chapter_title,
    unit_title
from {{ source('raw', 'chapters') }}
