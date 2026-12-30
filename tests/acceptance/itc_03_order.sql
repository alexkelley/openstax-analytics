-- ITC-3: Chapters that teach the topic come first, then chapters with a section that also
-- covers it, then chapters that only use it. Within a group, the most relevant come first,
-- and ties go in reading order.
-- The groups are worked out again here from the topic list. Relevance is checked without
-- repeating the model's formula: a chapter must not come after one in its group that uses
-- none of the topic's terms more often and at least one of them less often.
{{ config(enabled=false) }}  -- until mart_topic_chapters is built
with topic_section_keys as (
    select t.topic_slug, t.is_primary, m.module_key as section_key, m.chapter_key
    from {{ ref('topic_sections') }} t
    join {{ ref('stg_modules') }} m using (book_slug, chapter_number, section_number)
),
covered as (
    select topic_slug, chapter_key, case when bool_or(is_primary) then 1 else 2 end as topic_group
    from topic_section_keys
    group by 1, 2
),
uses as (
    select k.topic_slug, s.chapter_key, u.concept_key, sum(u.mention_count) as mentions
    from topic_section_keys k
    join {{ ref('fct_concept_usage') }} u on u.defining_section_key = k.section_key
    join {{ ref('dim_sections') }} s on s.section_key = u.section_key
    where k.is_primary
    group by 1, 2, 3
),
expected as (
    select topic_slug, chapter_key, coalesce(c.topic_group, 3) as topic_group
    from (select distinct topic_slug, chapter_key from uses) u
    full join covered c using (topic_slug, chapter_key)
),
listed as (
    select e.topic_slug, e.chapter_key, e.topic_group, m.chapter_rank, d.course_chapter_number
    from expected e
    join {{ ref('mart_topic_chapters') }} m using (topic_slug, chapter_key)
    join {{ ref('dim_chapters') }} d using (chapter_key)
),
-- Every pair in a group, with "later" listed after "earlier".
pairs as (
    select e.topic_slug, e.chapter_key as earlier, l.chapter_key as later,
           e.course_chapter_number as earlier_position, l.course_chapter_number as later_position
    from listed e
    join listed l on l.topic_slug = e.topic_slug and l.topic_group = e.topic_group
                 and l.chapter_rank > e.chapter_rank
),
terms as (
    select distinct topic_slug, concept_key from uses
),
compared as (
    select p.topic_slug, p.earlier, p.later, p.earlier_position, p.later_position,
           sum(case when coalesce(a.mentions, 0) > coalesce(b.mentions, 0) then 1 else 0 end) as earlier_ahead,
           sum(case when coalesce(b.mentions, 0) > coalesce(a.mentions, 0) then 1 else 0 end) as later_ahead
    from pairs p
    join terms t on t.topic_slug = p.topic_slug
    left join uses a on a.topic_slug = p.topic_slug and a.chapter_key = p.earlier and a.concept_key = t.concept_key
    left join uses b on b.topic_slug = p.topic_slug and b.chapter_key = p.later and b.concept_key = t.concept_key
    group by 1, 2, 3, 4, 5
),
examples (topic_slug, chapter_key, expected_rank) as (
    values ('newtons-laws', 'university-physics-volume-1/ch5', 1),
           ('newtons-laws', 'university-physics-volume-1/ch6', 2),
           ('newtons-laws', 'university-physics-volume-1/ch10', 3),
           ('newtons-laws', 'university-physics-volume-1/ch12', 4),
           ('electric-potential', 'university-physics-volume-2/ch7', 1)
)
select e.topic_slug, e.chapter_key, null as other_chapter, 'chapter missing from the list' as problem
from expected e
left join {{ ref('mart_topic_chapters') }} m using (topic_slug, chapter_key)
where m.chapter_rank is null

union all
select m.topic_slug, m.chapter_key, null, 'chapter listed that never uses the topic'
from {{ ref('mart_topic_chapters') }} m
left join expected e using (topic_slug, chapter_key)
where e.topic_group is null

union all
select e.topic_slug, l.chapter_key, e.chapter_key, 'listed after a chapter from a lower group'
from listed e
join listed l on l.topic_slug = e.topic_slug and l.chapter_rank > e.chapter_rank
             and l.topic_group < e.topic_group

union all
select topic_slug, later, earlier, 'listed after a less relevant chapter'
from compared
where later_ahead > 0 and earlier_ahead = 0

union all
select topic_slug, later, earlier, 'tie not in reading order'
from compared
where later_ahead = 0 and earlier_ahead = 0 and later_position < earlier_position

union all
select x.topic_slug, x.chapter_key, null, 'example: expected at rank ' || x.expected_rank
from examples x
left join {{ ref('mart_topic_chapters') }} m using (topic_slug, chapter_key)
where m.chapter_rank is distinct from x.expected_rank
