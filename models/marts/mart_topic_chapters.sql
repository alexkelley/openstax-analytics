-- Chapters for a topic: one row per topic and chapter that teaches, covers or uses it
-- (ITC-1), ranked for an instructor (ITC-3). The questions and key terms behind each row
-- are in mart_topic_chapter_questions (ITC-5) and mart_topic_chapter_terms (ITC-6).
-- What the list has to do: acceptance/instructor-topic-chapters.md.
with reading as (
    select chapter_key, round(sum(reading_minutes))::integer as reading_minutes
    from {{ ref('mart_section_metrics') }}
    group by 1
),
questions as (
    select topic_slug, chapter_key, count(*) as answered_questions
    from {{ ref('mart_topic_chapter_questions') }}
    group by 1, 2
),
ranked as (
    select t.*, c.course_slug, c.chapter_reference, c.chapter_title, p.topic_name, p.topic_order,
           -- Rounded so that a tie is a tie, whatever order the terms were added up in.
           row_number() over (partition by t.topic_slug
                              order by t.topic_group, round(t.relevance_score, 6) desc,
                                       c.course_chapter_number) as chapter_rank
    from {{ ref('int_topic_chapters') }} t
    join {{ ref('dim_chapters') }} c using (chapter_key)
    join {{ ref('topics') }} p using (topic_slug)
)
select
    r.topic_slug || '|' || r.chapter_key          as topic_chapter_key,
    r.topic_slug,
    r.topic_name,
    r.topic_order,
    r.course_slug,
    r.chapter_key,
    r.chapter_rank,
    r.chapter_rank <= 5                           as shown_first,
    r.topic_group,
    r.chapter_reference,
    r.chapter_title,
    g.reading_minutes,
    r.relevance_score,
    coalesce(q.answered_questions, 0)             as answered_questions
from ranked r
left join reading g using (chapter_key)
left join questions q on q.topic_slug = r.topic_slug and q.chapter_key = r.chapter_key
