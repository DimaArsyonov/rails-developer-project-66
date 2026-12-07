# frozen_string_literal: true

require 'dry/container'
require 'octokit'

class ApplicationContainer
  extend Dry::Container::Mixin

  if Rails.env.test?
    register(:github_client) { GithubClientStub }
    register(:git_client) { GitClientStub }
    register(:eslint_linter) { EslintLinterStub }
    register(:rubocop_linter) { RubocopLinterStub }
  else
    register(:github_client) { Octokit::Client }
    register(:git_client) { GitClient }
    register(:eslint_linter) { EslintLinter }
    register(:rubocop_linter) { RubocopLinter }
  end
end
