# frozen_string_literal: true

class EslintLinterStub
  def run(_path)
    {
      passed: true,
      output: {
        files: [],
        summary: {
          offense_count: 0
        }
      }.to_json
    }
  end
end
