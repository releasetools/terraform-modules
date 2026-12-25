# github-runners

Prepares one GitHub owner's repositories for self-hosted runners that a GitHub
App registers, such as runner scale sets. Call it once per owner, with a
`github` provider that acts on that owner:

- sets an Actions variable on every repository, which workflows read to pick
  the self-hosted label or fall back to a GitHub-hosted one.
- on an organization, optionally creates a runner group limited to the
  repositories and open to public ones. GitHub's Free plan has only the Default
  group, so leave `runner_group` null there.
- on a personal account, which has no runner groups, gives the App
  installation access to each repository. The installation keeps any other
  repository it already has.
- on every public repository, requires approval for runs from all outside
  contributors. A fork's pull request runs the fork's copy of the workflow,
  which can name the self-hosted label, so this keeps strangers' code off the
  runners. GitHub refuses the setting on private repositories.

The approval policy has no resource in the GitHub provider, so the module sets
it with `gh api` and never reads it back. Applying needs `gh` on the `PATH`,
logged in or given `GITHUB_TOKEN`. Removing a repository leaves its policy in
place.

## Usage

```hcl
provider "github" {
  alias = "acme"
  owner = "acme"
}

module "acme" {
  source    = "git::https://github.com/releasetools/terraform-modules.git//modules/github-runners?ref=v0.3.0"
  providers = { github = github.acme }

  owner           = "acme"
  installation_id = 12345678
  repositories    = ["cli", "homebrew-tap"]
  runner_group    = "mac-mini"
  runner_variable = { name = "MACOS_RUNNER", value = "mac-mini" }
}
```

A workflow then picks its runner with:

```yaml
runs-on: ${{ github.event.pull_request.head.repo.fork && 'macos-26' || vars.MACOS_RUNNER || 'macos-26' }}
```

Setting the variable's value to `macos-26` sends every job back to
GitHub-hosted runners.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `owner` | `string` | | The organization or personal account that owns the repositories. |
| `user` | `bool` | `false` | Whether `owner` is a personal account: one scope per repository, and installation access to each. |
| `installation_id` | `number` | | The App's installation ID on `owner`. It ends the installation's settings URL. |
| `repositories` | `list(string)` | | The repositories, under `owner`, whose jobs run on the self-hosted runners. |
| `runner_group` | `string` | `null` | The organization runner group to create. Null leaves runners in Default. |
| `runner_variable` | `object({name, value})` | | The Actions variable set on every repository. |

## Outputs

| Name | Description |
|---|---|
| `scopes` | Where runners register: a list of `{url, installation_id, runner_group}`, one for an organization and one per repository for a personal account. `runner_group` is null for Default. |

## Tests

```sh
tofu init -backend=false && tofu test
```

The tests plan against a mock provider, so they need no token. `terraform test`
runs them too.
