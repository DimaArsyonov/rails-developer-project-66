# frozen_string_literal: true

class Web::Repositories::ChecksController < Web::ApplicationController
  before_action :require_login
  before_action :set_repository

  def show
    @check = @repository.checks.find(params.expect(:id))
  end

  def create
    commit = github_client.commits(@repository.full_name).first

    check = @repository.checks.create!(
      commit_id: commit.sha
    )

    RepositoryCheckJob.perform_later(check.id)

    redirect_to repository_path(@repository)
  end

  private

  def set_repository
    @repository = current_user.repositories.find(
      params.expect(:repository_id)
    )
  end
end
