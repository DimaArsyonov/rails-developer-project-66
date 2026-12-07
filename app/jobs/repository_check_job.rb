# frozen_string_literal: true

require 'fileutils'

class RepositoryCheckJob < ApplicationJob
  queue_as :default

  def perform(check_id)
    check = Repository::Check.find(check_id)

    run_check(check)

    return unless check.failed? || (check.finished? && !check.passed?)

    CheckMailer.failed_check(check).deliver_now
  end

  private

  def run_check(check)
    destination = Rails.root.join(
      'tmp',
      'repository_checks',
      check.id.to_s
    )

    check.start_cloning!

    git_client = ApplicationContainer[:git_client].new

    repository_path = git_client.clone(
      repository_url: check.repository.clone_url,
      commit_id: check.commit_id,
      destination: destination
    )

    check.start_checking!

    linter = linter_for(check.repository.language)
    result = linter.run(repository_path)

    check.update!(
      passed: result.fetch(:passed),
      output: result.fetch(:output)
    )

    check.finish!
  rescue StandardError => e
    Rails.logger.error(e.full_message)

    check&.update!(output: e.message)
    check&.fail! if check&.may_fail?
  ensure
    FileUtils.rm_rf(destination) if destination
  end

  def linter_for(language)
    case language.to_s
    when 'ruby'
      ApplicationContainer[:rubocop_linter].new
    when 'javascript'
      ApplicationContainer[:eslint_linter].new
    else
      raise "Unsupported language: #{language}"
    end
  end
end
