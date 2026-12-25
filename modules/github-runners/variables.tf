variable "owner" {
  type        = string
  description = "The organization or personal account that owns the repositories. The caller's github provider must act on this owner."
}

variable "user" {
  type        = bool
  default     = false
  description = "Whether owner is a personal account. A personal account has no runner groups, so each of its repositories is a scope of its own, and the App installation gets access to each one."
}

variable "installation_id" {
  type        = number
  description = "The runner App's installation ID on owner. It ends the installation's settings URL."
}

variable "repositories" {
  type        = list(string)
  description = "The repositories, under owner, whose jobs run on the self-hosted runners."
}

variable "runner_group" {
  type        = string
  default     = null
  description = "The organization runner group to create, limited to repositories. Null leaves the runners in the Default group, the only one GitHub's Free plan has."
}

variable "runner_variable" {
  type = object({
    name  = string
    value = string
  })
  description = "The Actions variable set on every repository, which workflows read to choose their runner, such as runs-on: $${{ vars.MACOS_RUNNER || 'macos-26' }}."
}
