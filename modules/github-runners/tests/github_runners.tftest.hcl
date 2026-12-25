mock_provider "github" {
  alias = "public"

  mock_data "github_repository" {
    defaults = {
      visibility = "public"
      repo_id    = 7
    }
  }
}

mock_provider "github" {
  alias = "private"

  mock_data "github_repository" {
    defaults = {
      visibility = "private"
      repo_id    = 7
    }
  }
}

variables {
  installation_id = 42
  runner_variable = { name = "MACOS_RUNNER", value = "mac-mini" }
}

run "organization" {
  command   = plan
  providers = { github = github.public }

  variables {
    owner        = "acme"
    repositories = ["cli", "tap"]
    runner_group = "mac-mini"
  }

  assert {
    condition     = output.scopes == [{ url = "https://github.com/acme", installation_id = 42, runner_group = "mac-mini" }]
    error_message = "An organization is one scope in its runner group."
  }
  assert {
    condition     = github_actions_runner_group.this[0].selected_repository_ids == toset([7]) && github_actions_runner_group.this[0].visibility == "selected"
    error_message = "The runner group is limited to the repositories."
  }
  assert {
    condition     = keys(github_actions_variable.runner) == ["cli", "tap"] && github_actions_variable.runner["cli"].value == "mac-mini"
    error_message = "Every repository gets the runner variable."
  }
  assert {
    condition     = keys(terraform_data.fork_approval) == ["cli", "tap"]
    error_message = "Public repositories require approval for outside contributors."
  }
  assert {
    condition     = length(github_app_installation_repository.this) == 0
    error_message = "An organization installation needs no repository access."
  }
}

run "free_organization" {
  command   = plan
  providers = { github = github.private }

  variables {
    owner        = "acme"
    repositories = ["internal"]
  }

  assert {
    condition     = output.scopes == [{ url = "https://github.com/acme", installation_id = 42, runner_group = null }]
    error_message = "Without a runner group, the scope uses Default."
  }
  assert {
    condition     = length(github_actions_runner_group.this) == 0
    error_message = "No runner group is created."
  }
  assert {
    condition     = length(terraform_data.fork_approval) == 0
    error_message = "GitHub refuses fork approval on private repositories."
  }
}

run "personal_account" {
  command   = plan
  providers = { github = github.public }

  variables {
    owner        = "someone"
    user         = true
    repositories = ["a", "b"]
  }

  assert {
    condition = output.scopes == [
      { url = "https://github.com/someone/a", installation_id = 42, runner_group = null },
      { url = "https://github.com/someone/b", installation_id = 42, runner_group = null },
    ]
    error_message = "A personal account has one scope per repository."
  }
  assert {
    condition     = keys(github_app_installation_repository.this) == ["a", "b"] && github_app_installation_repository.this["a"].installation_id == "42"
    error_message = "The installation gets access to each repository."
  }
}

run "personal_account_has_no_runner_group" {
  command   = plan
  providers = { github = github.public }

  variables {
    owner        = "someone"
    user         = true
    repositories = ["a"]
    runner_group = "mac-mini"
  }

  expect_failures = [github_actions_runner_group.this]
}
