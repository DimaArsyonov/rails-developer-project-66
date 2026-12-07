# frozen_string_literal: true

require 'octokit'

class Web::RepositoriesController < Web::ApplicationController
  before_action :require_login

  def index
    @repositories = current_user.repositories
  end

  def show
    @repository = current_user.repositories.find(params.expect(:id))
    @checks = @repository.checks
                         .order(created_at: :desc)
                         .limit(10)
  end

  def new
    @repository = Repository.new
    @github_repositories = supported_repositories
  end

  def create
    github_repository = supported_repositories.find do |repository|
      repository.id.to_s == repository_params[:github_id]
    end

    @repository = Repository.new(
      user: current_user,
      github_id: github_repository.id,
      name: github_repository.name,
      full_name: github_repository.full_name,
      language: github_repository.language.downcase,
      clone_url: github_repository.clone_url,
      ssh_url: github_repository.ssh_url
    )

    if @repository.save
      install_webhook(@repository)
      redirect_to repositories_path
    else
      @github_repositories = supported_repositories
      render :new, status: :unprocessable_content
    end
  end

  private

  def repository_params
    params.expect(repository: [:github_id])
  end

  def github_repositories
    github_client.repos
  end

  def supported_repositories
    github_repositories.select do |repository|
      Repository::SUPPORTED_LANGUAGES
        .map(&:to_s)
        .include?(repository.language&.downcase)
    end
  end

  def install_webhook(repository)
    webhook_url = Rails.application.routes.url_helpers.api_checks_url(
      protocol: 'https'
    )

    github_client.create_hook(
      repository.full_name,
      'web',
      {
        url: webhook_url,
        content_type: 'json'
      },
      {
        events: ['push'],
        active: true
      }
    )
  end
end
