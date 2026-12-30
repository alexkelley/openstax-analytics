-- How often each chapter uses each of a topic's key terms, and what that adds to the
-- chapter's relevance.
select
    t.topic_slug,
    s.chapter_key,
    t.concept_key,
    t.term_display,
    t.term_normalized,
    sum(u.mention_count)                          as mentions,
    sum(u.mention_count) * t.weight               as score
from {{ ref('int_topic_terms') }} t
join {{ ref('fct_concept_usage') }} u using (concept_key)
join {{ ref('dim_sections') }} s using (section_key)
group by t.topic_slug, s.chapter_key, t.concept_key, t.term_display, t.term_normalized, t.weight
