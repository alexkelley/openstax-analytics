select
    e.exercise_key,
    e.module_key                                  as section_key,
    e.book_slug,
    e.chapter_key,
    e.chapter_number,
    e.section_label,
    e.exercise_category,
    e.is_end_of_chapter,
    e.problem_number,
    e.note_key,
    e.has_solution,
    e.problem_word_count
from {{ ref('int_exercises_numbered') }} e
