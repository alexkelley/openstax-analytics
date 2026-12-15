-- Reconciles every loaded chapter with the printed book: number of sections, numbered
-- end-of-chapter exercises, exercises with answers in the answer key, and Check Your
-- Understanding items. Returns one row per chapter and measure that disagrees.
with modeled as (
    select
        m.book_slug,
        m.chapter_number,
        count(distinct m.module_key) filter (where m.module_role = 'section') as sections,
        count(e.exercise_key) filter (where e.is_end_of_chapter)              as exercises,
        count(e.exercise_key) filter (where e.is_end_of_chapter and e.has_solution) as solved_exercises,
        count(distinct e.note_key) filter (where e.exercise_category = 'check_your_understanding') as check_understanding
    from {{ ref('stg_modules') }} m
    left join {{ ref('int_exercises_numbered') }} e using (module_key)
    where m.chapter_number is not null
    group by 1, 2
),
published as (
    select * from {{ ref('published_chapter_counts') }}
    where book_slug in (select book_slug from {{ ref('stg_books') }})
),
compared as (
    select
        p.book_slug, p.chapter_number,
        p.sections, m.sections as modeled_sections,
        p.exercises, m.exercises as modeled_exercises,
        p.solved_exercises, m.solved_exercises as modeled_solved_exercises,
        p.check_understanding, m.check_understanding as modeled_check_understanding
    from published p
    left join modeled m using (book_slug, chapter_number)
)
select * from compared
where modeled_sections is distinct from sections
   or modeled_exercises is distinct from exercises
   or modeled_solved_exercises is distinct from solved_exercises
   or modeled_check_understanding is distinct from check_understanding
