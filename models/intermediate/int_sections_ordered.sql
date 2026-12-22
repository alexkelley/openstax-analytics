-- Teaching modules (chapter introductions and sections) in reading order. A course is an
-- ordered list of books (seeds courses and book_registry), so positions are calculated
-- per course and start again at 1 in each one. "Before" and "after" in the concept models
-- mean earlier or later in the same course. The position is for ordering only; readers
-- see the printed reference.
with modules as (
    select * from {{ ref('stg_modules') }}
    where module_role in ('introduction', 'section')
),
books as (
    select book_slug, course_slug, book_order, volume_label from {{ ref('book_registry') }}
)
select
    m.module_key                                  as section_key,
    b.course_slug,
    m.book_slug,
    b.book_order,
    b.volume_label,
    m.chapter_key,
    m.chapter_number,
    m.section_number,
    m.section_label,
    m.module_role,
    m.module_title                                as section_title,
    dense_rank() over (partition by b.course_slug
                       order by b.book_order, m.chapter_number) as course_chapter_number,
    row_number() over (partition by m.book_slug
                       order by m.chapter_number, m.position_in_chapter) as book_ordinal,
    row_number() over (partition by b.course_slug
                       order by b.book_order, m.chapter_number, m.position_in_chapter) as course_position
from modules m
join books b using (book_slug)
