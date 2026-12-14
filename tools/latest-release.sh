#!/bin/sh
#
# Print the tag of the newest published release of a project that ships a
# package asset.
#
# usage: tools/latest-release.sh OWNER/NAME
#
# "Newest" is by publication date, not by the release GitHub marks as the
# latest one. Projects such as anomalyco/opencode keep that mark on an older
# line so that their installer resolves the combined release, and the newer
# line would never be collected.
#
# Releases without a .deb or .rpm asset are skipped. anomalyco/opencode also
# publishes helper releases, such as process-daemon-v0.6.1, after the desktop
# ones. Those carry no package, and picking them would publish no asset and
# record a version that hides the real package from watch.yml.

set -eu

project=${1:?usage: latest-release.sh OWNER/NAME}

gh api "repos/$project/releases?per_page=100" \
	--jq '[.[] | select(.draft | not) | select(.prerelease | not)
		| select([.assets[].name] | any(test("\\.(deb|rpm)$")))]
		| sort_by(.published_at) | last | .tag_name // empty'
