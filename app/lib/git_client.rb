# frozen_string_literal: true

require 'fileutils'
require 'open3'

class GitClient
  def clone(repository_url:, commit_id:, destination:)
    FileUtils.rm_rf(destination)
    FileUtils.mkdir_p(destination.dirname)

    run!(
      'git',
      'clone',
      '--quiet',
      repository_url,
      destination.to_s
    )

    run!(
      'git',
      '-C',
      destination.to_s,
      'checkout',
      '--quiet',
      commit_id
    )

    destination
  end

  private

  def run!(*command)
    stdout, stderr, exit_status = Open3.popen3(*command) do |_stdin, stdout, stderr, wait_thr|
      [
        stdout.read,
        stderr.read,
        wait_thr.value
      ]
    end

    return stdout if exit_status.exitstatus.zero?

    raise "Git command failed: #{stderr}"
  end
end
