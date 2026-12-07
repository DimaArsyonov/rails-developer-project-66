# frozen_string_literal: true

require 'json'
require 'open3'
require 'pathname'

class EslintLinter
  def run(path)
    stdout, stderr, exit_status = Open3.popen3(
      Rails.root.join('node_modules/.bin/eslint').to_s,
      '--config',
      Rails.root.join('eslint.config.mjs').to_s,
      '--format',
      'json',
      path.to_s
    ) do |_stdin, stdout, stderr, wait_thr|
      [
        stdout.read,
        stderr.read,
        wait_thr.value
      ]
    end

    raise "ESLint failed: #{stderr}" if exit_status.exitstatus > 1

    eslint_report = JSON.parse(stdout)
    report = normalize_report(eslint_report, path)

    {
      passed: report.dig(:summary, :offense_count).zero?,
      output: report.to_json
    }
  end

  private

  def normalize_report(eslint_report, repository_path)
    files = eslint_report.map do |file|
      {
        path: relative_path(file['filePath'], repository_path),
        offenses: file['messages'].map do |message|
          {
            message: message['message'],
            cop_name: message['ruleId'] || 'ESLint',
            location: {
              line: message['line'],
              column: message['column']
            }
          }
        end
      }
    end

    {
      files: files,
      summary: {
        offense_count: files.sum { |file| file[:offenses].size }
      }
    }
  end

  def relative_path(file_path, repository_path)
    Pathname.new(file_path)
            .relative_path_from(Pathname.new(repository_path))
            .to_s
  end
end
