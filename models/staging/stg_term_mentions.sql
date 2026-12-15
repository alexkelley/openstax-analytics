-- One row per <term> element in body text: where the book introduces a term inline.
select
    book_slug || '/' || module_id || '@' || document_order as mention_key,
    book_slug || '/' || module_id                 as module_key,
    book_slug,
    module_id,
    element_id,
    document_order::integer                       as document_order,
    term_text,
    lower(trim(term_text))                        as term_normalized
from {{ source('raw', 'term_mentions') }}
