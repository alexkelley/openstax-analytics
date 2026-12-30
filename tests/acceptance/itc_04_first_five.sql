-- ITC-4: The first 5 chapters are shown, with an option to see the rest.
-- The page shows shown_first and puts the others behind the option, so this checks that
-- ranks run 1, 2, 3... with no gaps and that exactly the first 5 are marked.
-- That the option appears only when there are more than 5 is checked on the page.
{{ config(enabled=false) }}  -- until mart_topic_chapters is built
with numbered as (
    select topic_slug, chapter_key, chapter_rank, shown_first,
           row_number() over (partition by topic_slug order by chapter_rank, chapter_key) as position
    from {{ ref('mart_topic_chapters') }}
)
select *
from numbered
where chapter_rank is distinct from position
   or shown_first is distinct from (position <= 5)
