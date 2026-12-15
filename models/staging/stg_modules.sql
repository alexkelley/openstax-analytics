-- One row per module (the CNXML unit of content). Sections are numbered within their
-- chapter; the chapter introduction is section 0.
select
    book_slug || '/' || module_id                 as module_key,
    book_slug,
    module_id,
    module_uuid,
    module_role,
    case when chapter_number is not null
         then book_slug || '/ch' || chapter_number end as chapter_key,
    chapter_number::integer                       as chapter_number,
    section_number::integer                       as section_number,
    position_in_chapter::integer                  as position_in_chapter,
    case when module_role in ('introduction', 'section')
         then chapter_number || '.' || section_number end as section_label,
    module_title,
    word_count::integer                           as word_count
from {{ source('raw', 'modules') }}
