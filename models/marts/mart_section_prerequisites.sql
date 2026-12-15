-- Prerequisite graph: an edge from section A to a later section B when B uses concepts
-- first defined in A. Weight = number of such concepts.
with usage as (
    select * from {{ ref('fct_concept_usage') }}
    where usage_relation = 'after_definition'
),
concepts as (
    select concept_key, term_display from {{ ref('int_concepts') }}
)
select
    u.defining_section_key || '>' || u.section_key as edge_key,
    u.defining_section_key                        as prerequisite_section_key,
    u.section_key                                 as dependent_section_key,
    bool_or(u.is_cross_chapter)                   as is_cross_chapter,
    bool_or(u.is_cross_book)                      as is_cross_book,
    count(*)                                      as shared_concepts,
    string_agg(c.term_display, ', ' order by u.mention_count desc, c.term_display) as concepts
from usage u
join concepts c using (concept_key)
group by 1, 2, 3
