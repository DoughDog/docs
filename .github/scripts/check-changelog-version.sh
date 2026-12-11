#!/bin/sh
# Fails unless the changelog has an entry for the API reference's version: an
# <Update> that opens on its own line with description "v" plus the spec's
# info.version. A raised info.version fails here until the changelog has its
# entry.
set -eu

spec="${1:-api-reference/openapi.json}"
changelog="${2:-api-reference/changelog.mdx}"

version=$(node -e 'process.stdout.write(String(JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).info.version))' "$spec")

[ -f "$changelog" ] || { echo "::error::${changelog} not found."; exit 1; }

if grep -E '^[[:space:]]*<Update ' "$changelog" | grep -Fq "description=\"v${version}\""; then
	echo "$changelog has the entry for v${version}."
else
	echo "::error file=${changelog}::No <Update description=\"v${version}\"> entry for info.version ${version} in ${spec}. Add one to the changelog."
	exit 1
fi
