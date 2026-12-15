-- One row per link. link_type: cross_module (to another module, possibly in another
-- volume), internal (to an element in the same module) or external (URL).
select
    book_slug || '/' || module_id || '@' || document_order as link_key,
    book_slug || '/' || module_id                 as module_key,
    book_slug,
    module_id,
    document_order::integer                       as document_order,
    case
        when target_document is not null then 'cross_module'
        when url is not null then 'external'
        when target_id is not null then 'internal'
        else 'unknown'
    end                                           as link_type,
    target_document                               as target_module_id,
    target_id                                     as target_element_id,
    url,
    link_text
from {{ source('raw', 'links') }}
