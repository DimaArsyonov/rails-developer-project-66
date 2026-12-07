# frozen_string_literal: true

class Api::ChecksController < ApplicationController
  skip_forgery_protection

  def create
    return head :ok if request.headers['X-GitHub-Event'] == 'ping'

    repository = Repository.find_by!(full_name: repository_full_name)

    check = repository.checks.create!(
      commit_id: commit_id(repository)
    )

    RepositoryCheckJob.perform_later(check.id)

    head :ok
  end

  private

  def repository_full_name
    params.require(:repository).require(:full_name)
  end

  def commit_id(repository)
    params[:after].presence || latest_commit_id(repository)
  end

  def latest_commit_id(repository)
    github_client = ApplicationContainer[:github_client].new(
      access_token: repository.user.token,
      auto_paginate: true
    )

    github_client.commits(repository.full_name).first.sha
  end
end
