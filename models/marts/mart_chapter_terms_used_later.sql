-- Chapter study plan, "worth learning well" (CSP-5): up to 10 key terms taught in a
-- chapter that later chapters rely on. Those used in the most later chapters come first;
-- ties go to the term used more in those chapters.
with later_use as (
    select
        d.chapter_key,
        u.concept_key,
        u.defining_section_key,
        count(distinct s.chapter_key)             as later_chapters_using,
        sum(u.mention_count)                      as later_mentions
    from {{ ref('fct_concept_usage') }} u
    join {{ ref('dim_sections') }} s on s.section_key = u.section_key
    join {{ ref('dim_sections') }} d on d.section_key = u.defining_section_key
    where u.usage_relation = 'after_definition' and u.is_cross_chapter
    group by 1, 2, 3
),
ranked as (
    select l.*, c.term_display,
           row_number() over (partition by l.chapter_key
                              order by l.later_chapters_using desc, l.later_mentions desc, c.term_normalized) as term_rank
    from later_use l
    join {{ ref('dim_concepts') }} c using (concept_key)
)
select
    r.chapter_key || '|' || r.concept_key         as chapter_term_key,
    r.chapter_key,
    r.concept_key,
    r.term_rank,
    r.term_display                                as term,
    d.section_reference                           as taught_in,
    d.section_title                               as taught_in_title,
    r.later_chapters_using,
    r.later_mentions
from ranked r
join {{ ref('dim_sections') }} d on d.section_key = r.defining_section_key
where r.term_rank <= 10
