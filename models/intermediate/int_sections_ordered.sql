-- Teaching modules (chapter introductions and sections) in reading order, within each
-- book and across all books (the three volumes read as one course, chapters 1–44). "Before" and "after" in the concept models use these.
with modules as (
    select * from {{ ref('stg_modules') }}
    where module_role in ('introduction', 'section')
),
books as (
    select book_slug, book_order from {{ ref('book_registry') }}
)
select
    m.module_key                                  as section_key,
    m.book_slug,
    b.book_order,
    m.chapter_key,
    m.chapter_number,
    m.section_number,
    m.section_label,
    m.module_role,
    m.module_title                                as section_title,
    dense_rank() over (order by b.book_order, m.chapter_number) as course_chapter_number,
    row_number() over (partition by m.book_slug
                       order by m.chapter_number, m.position_in_chapter) as book_ordinal,
    row_number() over (order by b.book_order, m.chapter_number, m.position_in_chapter) as global_ordinal
from modules m
join books b using (book_slug)
