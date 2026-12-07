# frozen_string_literal: true

require 'test_helper'

class Api::ChecksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)

    github_repository = ApplicationContainer[:github_client]
                        .new
                        .repos
                        .first

    @repository = @user.repositories.create!(
      github_id: github_repository.id,
      name: github_repository.name,
      full_name: github_repository.full_name,
      language: github_repository.language.downcase,
      clone_url: github_repository.clone_url,
      ssh_url: github_repository.ssh_url
    )
  end

  test 'creates and performs repository check' do
    assert_difference('Repository::Check.count', 1) do
      post api_checks_path,
           params: {
             repository: {
               full_name: @repository.full_name
             }
           },
           as: :json
    end

    assert_response :ok

    check = @repository.checks.order(created_at: :desc).first

    assert { check.commit_id.present? }
    assert { check.finished? }
    assert { check.passed? }
  end
end
