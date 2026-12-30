-- ITC-6: Each chapter shows up to three of the topic's key terms that put it on the list.
-- The terms each chapter uses are worked out again here. The order is checked without the
-- model's formula: a shown term must not be beaten by one that the chapter uses at least as
-- often and that fewer chapters use at all (or more often, and no more chapters use).
-- Example: Newton's Laws, Vol 1 ch 16 (Waves) shows "tension" first.
with sections as (
    select section_key, chapter_key from {{ ref('dim_sections') }}
),
spread as (
    select u.concept_key, count(distinct s.chapter_key) as chapters_using
    from {{ ref('fct_concept_usage') }} u join sections s using (section_key)
    group by 1
),
used as (
    select t.topic_slug, s.chapter_key, u.concept_key, sum(u.mention_count) as mentions,
           min(p.chapters_using) as chapters_using
    from {{ ref('topic_sections') }} t
    join {{ ref('stg_modules') }} m using (book_slug, chapter_number, section_number)
    join {{ ref('fct_concept_usage') }} u on u.defining_section_key = m.module_key
    join sections s on s.section_key = u.section_key
    join spread p on p.concept_key = u.concept_key
    where t.is_primary
    group by 1, 2, 3
),
listed as (
    select * from {{ ref('mart_topic_chapter_terms') }}
),
ranked as (
    select u.*, coalesce(l.term_rank, 999) as term_rank
    from used u
    left join listed l using (topic_slug, chapter_key, concept_key)
),
counts as (
    select m.topic_slug, m.chapter_key,
           (select count(*) from used u where u.topic_slug = m.topic_slug and u.chapter_key = m.chapter_key) as available,
           (select count(*) from listed l where l.topic_slug = m.topic_slug and l.chapter_key = m.chapter_key) as shown,
           (select max(term_rank) from listed l where l.topic_slug = m.topic_slug and l.chapter_key = m.chapter_key) as last_rank
    from {{ ref('mart_topic_chapters') }} m
)
select topic_slug, chapter_key, null as term, 'wrong number of terms shown' as problem
from counts
where shown <> least(available, 3) or coalesce(last_rank, 0) <> shown

union all
select l.topic_slug, l.chapter_key, l.term, 'not a term of the topic used in this chapter'
from listed l
left join used u using (topic_slug, chapter_key, concept_key)
where u.mentions is null or u.mentions <> l.mentions

union all
select a.topic_slug, a.chapter_key, a.concept_key, 'shown after a weaker term'
from ranked a
join ranked b on b.topic_slug = a.topic_slug and b.chapter_key = a.chapter_key
             and b.term_rank < a.term_rank
where a.mentions >= b.mentions and a.chapters_using <= b.chapters_using
  and (a.mentions > b.mentions or a.chapters_using < b.chapters_using)

union all
select 'newtons-laws', 'university-physics-volume-1/ch16', 'tension', 'example: should be first'
where not exists (select 1 from listed where topic_slug = 'newtons-laws'
                  and chapter_key = 'university-physics-volume-1/ch16'
                  and term_rank = 1 and lower(term) = 'tension')
