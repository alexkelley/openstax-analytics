-- Chapters for a topic, why it's listed (ITC-6): up to three of the topic's key terms,
-- those that add most to the chapter's relevance first.
with ranked as (
    select *,
           row_number() over (partition by topic_slug, chapter_key
                              order by score desc, mentions desc, term_normalized) as term_rank
    from {{ ref('int_topic_chapter_usage') }}
)
select
    topic_slug || '|' || chapter_key || '|' || concept_key as topic_chapter_term_key,
    topic_slug,
    chapter_key,
    concept_key,
    term_rank,
    term_display                                  as term,
    mentions
from ranked
where term_rank <= 3
