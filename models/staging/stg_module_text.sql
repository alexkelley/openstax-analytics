select
    book_slug || '/' || module_id                 as module_key,
    body_word_count::integer                      as body_word_count,
    body_text,
    lower(body_text)                              as body_text_lower
from {{ source('raw', 'module_text') }}
