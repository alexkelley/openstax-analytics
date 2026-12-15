-- Data-quality signal, not a hard rule: concepts whose defining section never uses the
-- term in its body text. Usually a glossary term written differently from the text
-- (symbols, abbreviations, inflections the simple plural rule misses).
{{ config(severity='warn') }}
select c.concept_key, c.term_display, c.defining_section_key
from {{ ref('dim_concepts') }} c
where not exists (
    select 1 from {{ ref('fct_concept_usage') }} u
    where u.concept_key = c.concept_key and u.usage_relation = 'defining'
)
