-- The loaded text comes from the commit pinned in book_registry.
select r.book_slug, r.pinned_commit, b.source_commit
from {{ ref('book_registry') }} r
left join {{ ref('stg_books') }} b using (book_slug)
where b.source_commit is distinct from r.pinned_commit
