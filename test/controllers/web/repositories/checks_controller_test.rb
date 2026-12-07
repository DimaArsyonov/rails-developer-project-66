# frozen_string_literal: true

require 'test_helper'

class Web::Repositories::ChecksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)

    post '/test/session', params: {
      email: @user.email
    }

    github_repository = ApplicationContainer[:github_client]
                        .new
                        .repos
                        .find { |repository| repository.language == 'JavaScript' }

    @repository = @user.repositories.create!(
      github_id: github_repository.id,
      name: github_repository.name,
      full_name: github_repository.full_name,
      language: github_repository.language.downcase,
      clone_url: github_repository.clone_url,
      ssh_url: github_repository.ssh_url
    )
  end

  test 'checks javascript repository' do
    assert_difference('Repository::Check.count', 1) do
      post repository_checks_url(@repository)
    end

    check = Repository::Check.last

    assert_redirected_to repository_url(@repository)

    assert { check.repository == @repository }
    assert { check.commit_id.present? }
    assert { check.reload.finished? }
    assert { check.passed? }
  end
end
