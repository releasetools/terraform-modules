# Changelog

## 0.4.0 - 2026-12-29

### Added

The github-app module's `create-github-app.sh` can store a new App's
credentials in one repository environment. Set `REPO` and `ENVIRONMENT`; the
environment must already exist. Without them the credentials still go to the
organization. The github-app module also works with OpenTofu, checked with
1.13.13.

## 0.3.0 - 2026-12-26

### Changed

The github-repo module's default ruleset requires linear, signed history
and pull requests, permits squash and rebase merges, and blocks deletion
and force pushes. The ruleset input exposes the settings supported by the
GitHub provider. To permit merge commits, remove
required_linear_history from ruleset.rules and set
ruleset_allowed_merge_methods to ["squash", "merge"]. The module uses the
GitHub provider through a ruleset submodule that also accepts existing
repositories directly. Callers can require status checks such as allow,
with optional integration IDs and configurable enforcement policies.
Terraform maps existing ruleset state to the submodule.
Dismissal restrictions and extra approval for unattributed changes remain
outside Terraform's control. GitHub provider 6.13 or later within version 6 is required.

### Added

New GitHub Apps request permission to open pull requests. Existing Apps
need that permission enabled in their settings and approved on each installation.

The new github-runners module prepares one owner's repositories for
self-hosted runners that a GitHub App registers. On each repository it sets
an Actions variable that workflows read to choose their runner, and on public
repositories it requires approval for runs from outside contributors. An
organization can get a runner group limited to those repositories, and a
personal account's App installation gets access to each one. Applying the
module needs `gh` on the PATH.

## 0.2.0 - 2026-09-20

### Changed

New GitHub Apps request write access to repository contents so automation
can push commits. Existing Apps need that permission enabled in their settings
and approved on each installation.

## 0.1.0 - 2026-06-18

### Added

The `github-repo` module configures repositories and their branch rules.
The `github-app` module creates automation Apps and manages installation access.
