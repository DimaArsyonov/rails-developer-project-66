# frozen_string_literal: true

require 'fileutils'

class GitClientStub
  def clone(repository_url:, commit_id:, destination:) # rubocop:disable Lint/UnusedMethodArgument
    FileUtils.mkdir_p(destination)

    destination
  end
end
