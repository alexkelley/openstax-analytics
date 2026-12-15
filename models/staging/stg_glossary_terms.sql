-- One row per glossary definition. term_normalized is the join key for matching term
-- mentions to definitions (case- and whitespace-insensitive).
select
    book_slug || '/' || module_id || '#' || definition_id as definition_key,
    book_slug || '/' || module_id                 as module_key,
    book_slug,
    module_id,
    definition_id,
    term_text,
    lower(trim(term_text))                        as term_normalized,
    meaning_text
from {{ source('raw', 'glossary_terms') }}
