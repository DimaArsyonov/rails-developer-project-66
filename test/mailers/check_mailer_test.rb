# frozen_string_literal: true

require 'test_helper'

class CheckMailerTest < ActionMailer::TestCase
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

    @check = @repository.checks.create!(
      commit_id: 'abc123',
      aasm_state: 'finished',
      passed: false
    )
  end

  test 'sends failed check report' do
    email = CheckMailer.failed_check(@check)

    assert_emails 1 do
      email.deliver_now
    end

    assert { email.to == [@user.email] }
    assert { email.subject.include?(@repository.full_name) }
    assert { email.html_part.body.decoded.include?(@check.commit_id) }
  end
end
