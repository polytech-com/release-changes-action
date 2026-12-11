# Release Changes

![GitHub release](https://img.shields.io/github/v/release/polytech-com/release-changes-action) ![GitHub](https://img.shields.io/github/license/polytech-com/release-changes-action)

GitHub Actions for checking changes between releases.

<p align="center">
  <img src="https://github.com/polytech-com/release-changes-action/raw/main/action.png" width="75%">
</p>

Changes are found by looking at new commits since the latest published GitHub release (the one GitHub marks as `Latest`, i.e. the newest non-draft, non-prerelease release). This can be helpful for skipping upload of sheduled builds etc. and an alternative to always upload on push.

Resolving the latest release uses the `gh` CLI, so the job must have `gh` available (it is preinstalled on GitHub-hosted runners) and a token in the environment as `GH_TOKEN` or `GITHUB_TOKEN`. The checkout must include history back to the latest release so commits can be counted (e.g. `fetch-depth: 0`).

## Usage

Below is an example of skipping upload of releases to GitHub for sheduled builds and workflow dispatch triggers when no new commits have been added since last release. Pull requests will always indicate no changes.

```yml
name: ci

on:
  workflow_dispatch:
  schedule:
    - cron: '0 18 * * 1-5'
  pull_request:
    branches:
      - main

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v2
        with:
          fetch-depth: 0
      - name: Build
        run: ./build.sh
      - name: Check release changes
        uses: polytech-com/release-changes-action@v2
        id: release
        env:
          GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}
      - name: Upload to GitHub
        uses: softprops/action-gh-release@v1
        if: ${{ steps.release.outputs.changes == 'true' }}
        with:
          target_commitish: ${{ github.sha }}
```

## Inputs

The following input values are supported and can be changed if needed.

| Name | Type | Description | Default |
| --- | --- | --- | --- |
| `sha` | `string` | The commit SHA that triggered the workflow run | `${{ github.sha }}` |
| `ref_name` | `string` | The branch or tag name that triggered the workflow run | `${{ github.ref_name }}` |

## Outputs

The following outputs are supported.

| Name | Type | Description |
| --- | --- | --- |
| `changes` | `boolean` | Indicates if there are changes from the latest release |
| `latest` | `string` | The tag of the latest published release used as the baseline |
