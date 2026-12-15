select
    b.book_slug,
    r.book_order,
    b.book_title,
    b.license_name,
    b.license_url,
    'https://github.com/' || b.source_repo       as source_url,
    b.source_commit,
    b.source_commit_date
from {{ ref('stg_books') }} b
join {{ ref('book_registry') }} r using (book_slug)
