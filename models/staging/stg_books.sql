select
    book_slug,
    book_title,
    book_uuid,
    language,
    license_name,
    license_url,
    source_repo,
    source_commit,
    source_commit_date::date                      as source_commit_date
from {{ source('raw', 'books') }}
