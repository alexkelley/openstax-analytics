select
    book_slug,
    book_title,
    book_uuid,
    language,
    license_name,
    license_url,
    source_repo,
    source_commit
from {{ source('raw', 'books') }}
