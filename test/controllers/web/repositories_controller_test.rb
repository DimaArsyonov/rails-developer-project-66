# frozen_string_literal: true

require 'test_helper'

class Web::RepositoriesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)

    post '/test/session', params: {
      email: @user.email
    }
  end

  test 'shows repositories of current user' do
    repository = @user.repositories.create!(
      github_id: 111,
      name: 'existing-project',
      full_name: 'test-user/existing-project',
      language: 'ruby',
      clone_url: 'https://github.com/test-user/existing-project.git',
      ssh_url: 'git@github.com:test-user/existing-project.git'
    )

    get repositories_url

    assert_response :success
    assert { response.body.include?(repository.full_name) }
  end

  test 'creates repository' do
    github_repository = ApplicationContainer[:github_client].new.repos.first

    assert_difference('Repository.count', 1) do
      post repositories_url, params: {
        repository: {
          github_id: github_repository.id
        }
      }
    end

    repository = Repository.last

    assert_redirected_to repositories_url

    assert { repository.user == @user }
    assert { repository.github_id == github_repository.id }
    assert { repository.name == github_repository.name }
    assert { repository.full_name == github_repository.full_name }
    assert { repository.language == github_repository.language.downcase }
  end

  test 'creates javascript repository' do
    github_repository = ApplicationContainer[:github_client]
                        .new
                        .repos
                        .find { |repository| repository.language == 'JavaScript' }

    assert_difference('Repository.count', 1) do
      post repositories_url, params: {
        repository: {
          github_id: github_repository.id
        }
      }
    end

    repository = Repository.last

    assert_redirected_to repositories_url

    assert { repository.github_id == github_repository.id }
    assert { repository.full_name == github_repository.full_name }
    assert { repository.language == 'javascript' }
  end
end
