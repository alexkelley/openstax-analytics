-- One row per exercise, categorized by where it sits in the module.
with exercises as (
    select * from {{ source('raw', 'exercises') }}
),
categories as (
    select * from {{ ref('exercise_categories') }}
)
select
    e.book_slug || '/' || e.module_id || '#' || e.exercise_id as exercise_key,
    e.book_slug || '/' || e.module_id             as module_key,
    e.book_slug,
    e.module_id,
    e.exercise_id,
    e.document_order::integer                     as document_order,
    coalesce(c_sec.exercise_category, c_note.exercise_category, 'other') as exercise_category,
    c_sec.category_order,
    coalesce(c_sec.is_end_of_chapter, false)      as is_end_of_chapter,
    case when e.note_id is not null
         then e.book_slug || '/' || e.module_id || '#' || e.note_id end as note_key,
    e.has_solution,
    e.problem_word_count::integer                 as problem_word_count,
    e.problem_text,
    lower(e.problem_text)                         as problem_text_lower
from exercises e
left join categories c_sec
    on e.section_class = c_sec.section_class
left join categories c_note
    on e.note_class = c_note.note_class
   and c_sec.section_class is null
