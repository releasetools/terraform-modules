# terraform-modules

Reusable Terraform modules for `releasetools`, kept in one repo so a change that
spans more than one module is a single PR and a single tag.

## Modules

| Module | What it does |
|---|---|
| [`github-repo`](modules/github-repo) | Create and configure a GitHub repository: settings, labels, environments, Actions permissions, and a branch ruleset. Optionally checks that required Actions secrets exist. |
| [`github-app`](modules/github-app) | Tooling for a shared GitHub App that automates repositories — create it from a manifest, store its credentials, and manage which repos its installation can reach. |
| [`github-runners`](modules/github-runners) | Prepare an owner's repositories for self-hosted runners registered by a GitHub App: a runner variable, a runner group or installation access, and fork approval on public repositories. |

## Referencing a module

Point `source` at the repo and the module's subdirectory with the `//` separator,
and pin a tag with `?ref=`:

```hcl
module "repo" {
  source = "git::https://github.com/releasetools/terraform-modules.git//modules/github-repo?ref=v0.2.0"
  # ...
}
```

Each module's own README has the full input/output reference.

## Versioning

One tag stream covers every module. A tag like `v0.1.0` pins the whole repo, so a
consumer that bumps `?ref=` moves all the modules it uses together. Release with
semver tags; consumers pin `?ref=`.

The root `VERSION` file holds the next release version for every module.
`.releasetools.yaml` declares one project with a shared `CHANGELOG.md`.
Pull requests run the releasetools version and changelog guards.

This repository follows the
[releasetools conventions](https://github.com/releasetools/conventions).
Use `/release-notes:write` from the `release-notes` plugin in the
`release-tools` marketplace to write a change's note in its PR and changelog.
Before tagging, use `/release-notes:prepare` to check the release's full notes.
Tags use `v` followed by the version in `VERSION`; tagging remains a manual step.
