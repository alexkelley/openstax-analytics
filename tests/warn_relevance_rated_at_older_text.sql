-- Ratings made at another commit than the one pinned now need another look.
{{ config(severity='warn') }}
select r.topic_slug, r.book_slug, r.chapter_number, r.rated_at_commit, b.pinned_commit
from {{ ref('topic_chapter_relevance') }} r
join {{ ref('book_registry') }} b using (book_slug)
where r.rated_at_commit <> b.pinned_commit
