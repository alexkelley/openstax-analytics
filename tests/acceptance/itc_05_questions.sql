-- ITC-5: Each chapter lists the numbers of its end-of-chapter questions on the topic that
-- have answers in the book. Every chapter that teaches or also covers the topic has at
-- least one. (That a chapter with none says so is checked on the page.)
-- Every answered question of every listed chapter is judged again here, starting from the
-- questions rather than the topic's terms, and compared with the list both ways.
with topic_section_keys as (
    select t.topic_slug, t.is_primary, m.module_key as section_key, m.chapter_key
    from {{ ref('topic_sections') }} t
    join {{ ref('stg_modules') }} m using (book_slug, chapter_number, section_number)
),
term_spread as (
    select u.concept_key, count(distinct s.chapter_key) as chapters_using
    from {{ ref('fct_concept_usage') }} u
    join {{ ref('dim_sections') }} s using (section_key)
    group by 1
),
specific_terms as (
    select k.topic_slug, c.match_term, c.is_case_sensitive
    from topic_section_keys k
    join {{ ref('dim_concepts') }} c on c.defining_section_key = k.section_key
    join term_spread p using (concept_key)
    where k.is_primary
      and p.chapters_using * 2 <= (select count(*) from {{ ref('stg_chapters') }})
),
judged as (
    select m.topic_slug, m.chapter_key, n.exercise_key, n.problem_number,
           case
               when n.exercise_category in ('conceptual_question', 'problem')
                    and exists (select 1 from topic_section_keys k
                                where k.topic_slug = m.topic_slug and k.chapter_key = m.chapter_key)
               then exists (select 1 from topic_section_keys k
                            where k.topic_slug = m.topic_slug and k.section_key = n.module_key)
               else exists (select 1 from specific_terms t
                            where t.topic_slug = m.topic_slug
                              and regexp_matches(case when t.is_case_sensitive then n.problem_text
                                                      else n.problem_text_lower end,
                                                 '\b' || regexp_escape(t.match_term) || '(s|es)?\b'))
           end as on_topic
    from {{ ref('mart_topic_chapters') }} m
    join {{ ref('int_exercises_numbered') }} n using (chapter_key)
    where n.is_end_of_chapter and n.has_solution
),
listed as (
    select * from {{ ref('mart_topic_chapter_questions') }}
),
examples (topic_slug, chapter_key, expected) as (
    values ('newtons-laws', 'university-physics-volume-1/ch5', 41),
           ('newtons-laws', 'university-physics-volume-1/ch6', 53)
)
select coalesce(j.topic_slug, l.topic_slug) as topic_slug,
       coalesce(j.chapter_key, l.chapter_key) as chapter_key,
       coalesce(j.problem_number, l.problem_number) as problem_number,
       case when l.exercise_key is null then 'question on the topic is missing'
            else 'question listed that is not on the topic, or has no answer' end as problem
from (select * from judged where on_topic) j
full join listed l on l.topic_slug = j.topic_slug and l.exercise_key = j.exercise_key
where l.exercise_key is null or j.exercise_key is null
   or l.problem_number is distinct from j.problem_number

union all
select m.topic_slug, m.chapter_key, null, 'teaches or covers the topic but has no question'
from {{ ref('mart_topic_chapters') }} m
where exists (select 1 from topic_section_keys k
              where k.topic_slug = m.topic_slug and k.chapter_key = m.chapter_key)
  and not exists (select 1 from listed l
                  where l.topic_slug = m.topic_slug and l.chapter_key = m.chapter_key)

union all
select m.topic_slug, m.chapter_key, null, 'question count does not match the list'
from {{ ref('mart_topic_chapters') }} m
where m.answered_questions is distinct from
      (select count(*) from listed l
       where l.topic_slug = m.topic_slug and l.chapter_key = m.chapter_key)

union all
select x.topic_slug, x.chapter_key, null, 'example: expected ' || x.expected || ' questions'
from examples x
where x.expected <> (select count(*) from listed l
                     where l.topic_slug = x.topic_slug and l.chapter_key = x.chapter_key)

union all
select 'friction', 'university-physics-volume-1/ch6', 109, 'example: should be listed'
where not exists (select 1 from listed where topic_slug = 'friction'
                  and chapter_key = 'university-physics-volume-1/ch6' and problem_number = 109)

union all
select topic_slug, chapter_key, problem_number, 'example: should not be listed'
from listed
where topic_slug = 'friction' and chapter_key = 'university-physics-volume-1/ch6'
  and problem_number = 93
