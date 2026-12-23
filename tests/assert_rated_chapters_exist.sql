-- Every rated chapter is a chapter of the book.
select r.topic_slug, r.book_slug, r.chapter_number
from {{ ref('topic_chapter_relevance') }} r
left join {{ ref('stg_chapters') }} c using (book_slug, chapter_number)
where c.chapter_key is null
