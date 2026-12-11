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

# Baseline on the latest published release, not the newest local tag: reused
# runners keep stale tags and branch prereleases aren't release boundaries.
# `gh release view` (no tag) reads the latest release directly; empty = none.
if ! RELEASE_LATEST=$(gh release view --json tagName --jq '.tagName' 2>/dev/null); then
  RELEASE_LATEST=""
fi

if [[ -z $RELEASE_LATEST ]]; then
  # No published release yet: everything up to the commit is a change.
  RELEASE_CHANGES=$(git rev-list --count "$GITHUB_SHA")
else
  # Force-refresh the tag: on a reused runner a local tag may exist but point
  # at a stale commit after being moved or recreated on origin.
  git fetch --no-tags --force origin "refs/tags/$RELEASE_LATEST:refs/tags/$RELEASE_LATEST"
  RELEASE_CHANGES=$(git rev-list --count "$RELEASE_LATEST..$GITHUB_SHA")
fi

echo -e "\U0001f680 Found $RELEASE_CHANGES change(s) for commit $GITHUB_SHA on $GITHUB_REF_NAME since ${RELEASE_LATEST:-<no release>}"

if [[ $RELEASE_CHANGES -gt 0 ]]; then
  echo "changes=true" >> "$GITHUB_OUTPUT"
else
  echo "changes=false" >> "$GITHUB_OUTPUT"
fi

echo "latest=$RELEASE_LATEST" >> "$GITHUB_OUTPUT"
