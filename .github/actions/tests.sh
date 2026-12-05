#!/bin/bash

# The plugin's own tests inside PKP's continuous integration (sourced by
# pkp-github-actions from the OJS root): the browser tests first, then the unit
# tests. Neither may be skipped because the other failed, so the status of both
# is kept and the worst one is returned.

set +e
status=0

# pkp-github-actions installs the theme as plugins/themes/<repository name>
# (JournalPulse), but its code and version.xml call it journalPulse, and on a
# case-sensitive file system OJS only finds it there. Move it where OJS's
# "Upload A New Plugin" would put it, then register its version.
mv "plugins/themes/${GITHUB_REPOSITORY#*/}" plugins/themes/journalPulse
plugin=plugins/themes/journalPulse
php lib/pkp/tools/installPluginVersion.php $plugin/version.xml

# PKP_CYPRESS_BROWSER: the Chrome 157 that pkp-github-actions sets up, as Chrome 158 breaks Cypress 12 (pkp/pkp-lib#13907)
npx cypress run --headless --browser "${PKP_CYPRESS_BROWSER:-chrome}" --config '{"specPattern":["plugins/themes/journalPulse/cypress/tests/functional/*.cy.js"]}'
cypress=$?
[ $cypress -ne 0 ] && status=$cypress

php lib/pkp/lib/vendor/bin/phpunit --configuration lib/pkp/tests/phpunit.xml --no-coverage $plugin/tests
phpunit=$?
[ $phpunit -ne 0 ] && status=$phpunit

echo "tests.sh: cypress=$cypress phpunit=$phpunit"
return $status
