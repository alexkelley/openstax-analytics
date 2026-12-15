-- The printed book numbers end-of-chapter exercises chapter-wide: all conceptual
-- questions first, then problems, additional problems and challenge problems, each
-- walked section by section in book order. The source stores them unnumbered, so the
-- numbering is derived here and reconciled against the published counts in tests.
with exercises as (
    select * from {{ ref('stg_exercises') }}
),
modules as (
    select * from {{ ref('stg_modules') }}
)
select
    e.*,
    m.chapter_key,
    m.chapter_number,
    m.section_number,
    m.section_label,
    case when e.is_end_of_chapter then
        row_number() over (
            partition by m.chapter_key, e.is_end_of_chapter
            order by e.category_order, m.position_in_chapter, e.document_order
        )
    end                                           as problem_number
from exercises e
join modules m using (module_key)
