-- One row per book in scope. Phase 1 joins this to the parsed collection metadata
-- (uuid, license, chapter list) loaded from the OpenStax source repos.
select
    book_slug,
    title                                         as book_title,
    subject,
    source_repo,
    'https://github.com/' || source_repo          as source_url,
    collection_file
from {{ ref('books') }}
