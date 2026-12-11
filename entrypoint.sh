#!/bin/bash
set -e

GITHUB_SHA=$1
GITHUB_REF_NAME=$2

if [[ $GITHUB_REF_NAME == */merge ]]; then
  echo -e "\U0001f680 Pull request detected. Setting changes to false"
  echo "changes=false" >> "$GITHUB_OUTPUT"
  echo "latest=" >> "$GITHUB_OUTPUT"
  exit 0
fi

# Baseline on the latest published release (via gh), not the newest local tag:
# reused runners keep stale tags and branch prerelease tags aren't boundaries.
RELEASE_LATEST=$(gh release list --limit 100 --json tagName,isLatest \
  --jq '.[] | select(.isLatest) | .tagName')

if [[ -z $RELEASE_LATEST ]]; then
  # No published release yet: everything up to the commit is a change.
  RELEASE_CHANGES=$(git rev-list --count "$GITHUB_SHA")
else
  # The release tag may not be present locally; fetch it before diffing.
  if ! git rev-parse -q --verify "refs/tags/$RELEASE_LATEST^{commit}" >/dev/null; then
    git fetch --no-tags origin "refs/tags/$RELEASE_LATEST:refs/tags/$RELEASE_LATEST"
  fi
  RELEASE_CHANGES=$(git rev-list --count "$RELEASE_LATEST..$GITHUB_SHA")
fi

echo -e "\U0001f680 Found $RELEASE_CHANGES change(s) for commit $GITHUB_SHA on $GITHUB_REF_NAME since ${RELEASE_LATEST:-<no release>}"

if [[ $RELEASE_CHANGES -gt 0 ]]; then
  echo "changes=true" >> "$GITHUB_OUTPUT"
else
  echo "changes=false" >> "$GITHUB_OUTPUT"
fi

echo "latest=$RELEASE_LATEST" >> "$GITHUB_OUTPUT"
