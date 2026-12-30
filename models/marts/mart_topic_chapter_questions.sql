-- Chapters for a topic, practice (ITC-5): the end-of-chapter questions on the topic that
-- have answers in the book.
--   matched_by = 'section'  a conceptual question or problem from a section that covers the topic
--   matched_by = 'text'     the question's text uses one of the topic's key terms. This judges
--                           additional and challenge problems, which the source files under
--                           the chapter's last section, and every question in a chapter that
--                           only uses the topic. Common terms ("force") don't count.
with questions as (
    select e.exercise_key, e.section_key, e.chapter_key, e.problem_number, x.problem_text, x.problem_text_lower,
           e.exercise_category in ('conceptual_question', 'problem') as belongs_to_section
    from {{ ref('fct_exercises') }} e
    join {{ ref('stg_exercises') }} x using (exercise_key)
    where e.is_end_of_chapter and e.has_solution
),
candidates as (
    select t.topic_slug, t.topic_group, q.*
    from {{ ref('int_topic_chapters') }} t
    join questions q using (chapter_key)
),
by_section as (
    select c.topic_slug, c.chapter_key, c.exercise_key, c.problem_number, 'section' as matched_by
    from candidates c
    join {{ ref('int_topic_sections') }} s
      on s.topic_slug = c.topic_slug and s.section_key = c.section_key
    where c.topic_group < 3 and c.belongs_to_section
),
by_text as (
    select distinct c.topic_slug, c.chapter_key, c.exercise_key, c.problem_number, 'text' as matched_by
    from candidates c
    join {{ ref('int_topic_terms') }} t
      on t.topic_slug = c.topic_slug
     and not t.is_common
     and contains(c.problem_text_lower, t.match_term)
    where (c.topic_group = 3 or not c.belongs_to_section)
      and regexp_matches(case when t.is_case_sensitive then c.problem_text else c.problem_text_lower end,
                         '\b' || regexp_escape(t.match_term) || '(s|es)?\b')
)
select topic_slug || '|' || exercise_key as topic_question_key, *
from (select * from by_section union all select * from by_text) q
