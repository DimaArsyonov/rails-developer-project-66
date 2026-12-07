# frozen_string_literal: true

class RubocopLinterStub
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
