-- A concept is a glossary term, normalized (case and whitespace), shared across books:
-- "kinetic energy" in Vol 1 and Vol 2 is one concept. Its home is the first section, in
-- reading order across all books, whose glossary defines it.
with definitions as (
    select g.*, s.global_ordinal
    from {{ ref('stg_glossary_terms') }} g
    join {{ ref('int_sections_ordered') }} s on s.section_key = g.module_key
),
ranked as (
    select *,
        row_number() over (partition by term_normalized order by global_ordinal, definition_key) as rn,
        count(*) over (partition by term_normalized)                       as definition_count,
        count(distinct book_slug) over (partition by term_normalized)      as books_defining
    from definitions
)
select
    md5(term_normalized)                          as concept_key,
    term_normalized,
    -- Match on the term without a trailing parenthetical: "binding energy (be)" ->
    -- "binding energy", "simple magnifier (or magnifying glass)" -> "simple magnifier".
    trim(regexp_replace(term_normalized, '\s*\(.*\)\s*$', '')) as match_term,
    term_text                                     as term_display,
    module_key                                    as defining_section_key,
    book_slug                                     as defining_book_slug,
    global_ordinal                                as defining_global_ordinal,
    definition_count,
    books_defining,
    -- Terms containing math or symbols are matched poorly in plain text; flagged, kept.
    not regexp_matches(trim(regexp_replace(term_normalized, '\s*\(.*\)\s*$', '')), '^[a-z0-9][a-z0-9 ''\-]*$') as has_symbols,
    meaning_text                                  as first_meaning_text
from ranked
where rn = 1
