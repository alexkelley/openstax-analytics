select
    book_slug || '/' || module_id || '#' || figure_id as figure_key,
    book_slug || '/' || module_id                 as module_key,
    book_slug,
    module_id,
    figure_id,
    document_order::integer                       as document_order,
    coalesce(section_class like 'review-%', false) as in_end_of_chapter_review,
    has_caption,
    has_title
from {{ source('raw', 'figures') }}
