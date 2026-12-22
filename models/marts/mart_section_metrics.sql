-- One row per section: size, practice, and how much it depends on earlier material.
with sections as (
    select * from {{ ref('dim_sections') }}
),
exercises as (
    select
        section_key,
        count(*) filter (where is_end_of_chapter)                   as end_of_chapter_exercises,
        count(*) filter (where is_end_of_chapter and has_solution)  as answered_exercises,
        count(distinct note_key) filter (where exercise_category = 'check_your_understanding') as check_understanding_items
    from {{ ref('fct_exercises') }}
    group by 1
),
figures as (
    select module_key as section_key, count(*) as figures
    from {{ ref('stg_figures') }}
    group by 1
),
concepts as (
    select
        section_key,
        count(*) filter (where usage_relation = 'defining')          as concepts_defined,
        count(*) filter (where usage_relation = 'after_definition')  as prerequisite_concepts,
        count(*) filter (where usage_relation = 'after_definition' and is_cross_chapter) as prerequisite_concepts_earlier_chapters,
        count(*) filter (where usage_relation = 'after_definition' and is_cross_book) as prerequisite_concepts_earlier_volumes,
        count(*) filter (where usage_relation = 'before_definition') as concepts_used_before_definition
    from {{ ref('fct_concept_usage') }}
    group by 1
)
select
    s.section_key,
    s.course_slug,
    s.book_slug,
    s.volume_label,
    s.chapter_key,
    s.chapter_number,
    s.course_chapter_number,
    s.module_role,
    s.section_label,
    s.section_reference,
    s.section_title,
    s.course_position,
    s.body_word_count,
    s.reading_minutes,
    coalesce(e.end_of_chapter_exercises, 0)       as end_of_chapter_exercises,
    coalesce(e.answered_exercises, 0)             as answered_exercises,
    coalesce(e.check_understanding_items, 0)      as check_understanding_items,
    coalesce(f.figures, 0)                        as figures,
    coalesce(c.concepts_defined, 0)               as concepts_defined,
    coalesce(c.prerequisite_concepts, 0)          as prerequisite_concepts,
    coalesce(c.prerequisite_concepts_earlier_chapters, 0) as prerequisite_concepts_earlier_chapters,
    coalesce(c.prerequisite_concepts_earlier_volumes, 0) as prerequisite_concepts_earlier_volumes,
    coalesce(c.concepts_used_before_definition, 0) as concepts_used_before_definition,
    b.source_commit_date                        as as_of_date
from sections s
join {{ ref('dim_books') }} b using (book_slug)
left join exercises e using (section_key)
left join figures f using (section_key)
left join concepts c using (section_key)
