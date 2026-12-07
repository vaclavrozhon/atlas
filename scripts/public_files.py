"""The static reader's distribution manifest. Source archives never belong on Pages."""
WEB_ASSETS = (
    '.nojekyll', 'app.js', 'proposal.js', 'style.css', 'math.js', 'problem-age.js', 'solution-status.js',
    'map.html', 'map.js', 'map.css', 'progress.js', 'progress.css', 'definitions.html', 'definitions.js',
)
EXPORT_FILES = (
    'index.html', 'progress.html', 'catalog.json', 'catalog.csv', 'data.js', 'areas.csv', 'sources.csv', 'coverage.json',
    'definitions.json', 'definitions-data.js', 'version.json', 'updates-delta.json',
    'selected-green.json', 'selected-green-top50.json',
    'selected-green-top100.json', 'selected-green-top200.json', 'solution-assessments.csv',
    'solution-assessments.json',
)

RETIRED_EXPORTS = (
    'selected-yellow.json', 'top100.json', 'top500.json', 'top1000.json',
    'top100-statements.json', 'importance-ranking.csv', 'importance-overview.md',
    'category-sizes.md', 'small-bucket-summaries.md', 'large-bucket-summaries.md',
    'textbook-additions.json', 'textbook-additions.csv',
)
