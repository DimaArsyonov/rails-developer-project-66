# frozen_string_literal: true

require 'open3'
require 'json'

class RubocopLinter
  def run(path)
    stdout, exit_status = Open3.popen3(
      'bundle',
      'exec',
      'rubocop',
      '--config',
      Rails.root.join('.rubocop.yml').to_s,
      '--format',
      'json',
      path.to_s
    ) do |_stdin, stdout, _stderr, wait_thr|
      [
        stdout.read,
        wait_thr.value
      ]
    end

    raise 'RuboCop failed' if exit_status.exitstatus > 1

    report = JSON.parse(stdout)

    {
      passed: report.dig('summary', 'offense_count').zero?,
      output: stdout
    }
  end
end
