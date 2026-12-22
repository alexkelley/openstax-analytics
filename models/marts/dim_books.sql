select
    b.book_slug,
    r.course_slug,
    c.course_title,
    r.book_order,
    r.volume_label,
    b.book_title,
    b.license_name,
    b.license_url,
    'https://github.com/' || b.source_repo       as source_url,
    b.source_commit,
    b.source_commit_date
from {{ ref('stg_books') }} b
join {{ ref('book_registry') }} r using (book_slug)
join {{ ref('courses') }} c using (course_slug)
