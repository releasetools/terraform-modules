data "github_repository" "this" {
  for_each = toset(var.repositories)

  full_name = "${var.owner}/${each.value}"
}

resource "github_actions_variable" "runner" {
  for_each = toset(var.repositories)

  repository    = each.value
  variable_name = var.runner_variable.name
  value         = var.runner_variable.value
}

# A fork's pull request runs the fork's copy of the workflow, which can name the
# self-hosted label, so public repositories hold every outside contributor's run
# for approval. GitHub refuses the setting on private repositories.
# shortcut: the provider has no resource for this policy, so the module never
# reads it back, and destroying it leaves the policy in place; switch to the
# provider's resource once it has one.
resource "terraform_data" "fork_approval" {
  for_each = toset([for name, repo in data.github_repository.this : name if repo.visibility == "public"])

  triggers_replace = "${var.owner}/${each.value}"

  provisioner "local-exec" {
    command = "gh api --silent --method PUT repos/${var.owner}/${each.value}/actions/permissions/fork-pr-contributor-approval -f approval_policy=all_external_contributors"
  }
}

# Additive: the installation keeps any other repository it already has.
resource "github_app_installation_repository" "this" {
  for_each = var.user ? toset(var.repositories) : toset([])

  installation_id = tostring(var.installation_id)
  repository      = each.value
}

resource "github_actions_runner_group" "this" {
  count = var.runner_group == null ? 0 : 1

  name                       = var.runner_group
  visibility                 = "selected"
  selected_repository_ids    = [for repo in data.github_repository.this : repo.repo_id]
  allows_public_repositories = true

  lifecycle {
    precondition {
      condition     = !var.user
      error_message = "A personal account has no runner groups: leave runner_group null when user is true."
    }
  }
}
