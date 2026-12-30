select
    c.concept_key,
    c.course_slug,
    c.term_normalized,
    c.term_display,
    c.match_term,
    c.is_case_sensitive,
    array_length(string_split(c.match_term, ' '))          as term_word_count,
    c.defining_section_key,
    c.defining_book_slug,
    c.definition_count,
    c.books_defining,
    c.has_symbols,
    coalesce(u.sections_using, 0)                 as sections_using,
    coalesce(u.total_mentions, 0)                 as total_mentions
from {{ ref('int_concepts') }} c
left join (
    select concept_key, count(*) as sections_using, sum(mention_count) as total_mentions
    from {{ ref('int_concept_usage') }}
    group by 1
) u using (concept_key)
