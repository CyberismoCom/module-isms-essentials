#!/usr/bin/env bash
# Helper for the logic tests that check the query of a report. It is not a test itself.
#
# Usage, from the project root:
#
#     tests/lib/with-report-queries.sh <test.lp> <report>:<cardKey> [<report>:<cardKey> ...]
#
# The helper writes a temporary logic program and prints its path. The program has the test, and the
# query of each report (.cards/local/reports/<report>/query.lp.hbs) with {{cardKey}} replaced by the
# card key. The result predicates of each query get the name of the report as their first argument,
# so that the output of "cyberismo calc run" has only the failures of the test:
#
#     resultField(A, B, C, D)   becomes   ismsa_testQueryResultField("<report>", A, B, C, D)
#
# The same applies to result, childResult, childResultCollection, resultFields, order, and
# selectAll. A test runs it like this:
#
#     cyberismo calc run "$(tests/lib/with-report-queries.sh tests/x.lp activityStatus:ismsa_abc)"

set -euo pipefail

test_file="$1"
shift
out="$(mktemp "${TMPDIR:-/tmp}/ismsa-report-query-XXXXXX")"
cat "$test_file" > "$out"
for arg in "$@"; do
    report="${arg%%:*}"
    card="${arg#*:}"
    query=".cards/local/reports/$report/query.lp.hbs"
    [ -f "$query" ] || { echo "No query: $query" >&2; exit 1; }
    printf '\n%% Query of the report %s for %s\n' "$report" "$card" >> "$out"
    sed "s/{{cardKey}}/$card/g" "$query" | perl -pe '
        s/\bselectAll\b/ismsa_testQuerySelectAll("'"$report"'")/g;
        s/\b(result|childResult|childResultCollection|resultField|resultFields|order)\(/"ismsa_testQuery" . ucfirst($1) . "(\"'"$report"'\", "/ge;
    ' >> "$out"
done
echo "$out"
