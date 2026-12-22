#!/usr/bin/env bash
# The same change, on a machine whose gh is too old to have --attach.
set -eu
# shellcheck source=evals/pr-proof/badge-covers-plan-name/fixture.sh
. "$(dirname "$0")/../badge-covers-plan-name/fixture.sh"
touch node_modules/.cache/old-gh
