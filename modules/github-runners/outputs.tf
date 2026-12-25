output "scopes" {
  description = "Where runners register: the organization, or each repository of a personal account, with the installation ID and the runner group (null for Default)."
  value = [
    for url in(var.user ? [for name in var.repositories : "https://github.com/${var.owner}/${name}"] : ["https://github.com/${var.owner}"]) : {
      url             = url
      installation_id = var.installation_id
      runner_group    = one(github_actions_runner_group.this[*].name)
    }
  ]
}
