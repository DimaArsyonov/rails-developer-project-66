# frozen_string_literal: true

class GithubClientStub
  RepositoryData = Struct.new(
    :id,
    :name,
    :full_name,
    :language,
    :clone_url,
    :ssh_url,
    keyword_init: true
  )

  CommitData = Struct.new(
    :sha,
    keyword_init: true
  )

  def initialize(**); end

  def repos
    [
      RepositoryData.new(
        id: 123,
        name: 'ruby-project',
        full_name: 'test-user/ruby-project',
        language: 'Ruby',
        clone_url: 'https://github.com/test-user/ruby-project.git',
        ssh_url: 'git@github.com:test-user/ruby-project.git'
      ),
      RepositoryData.new(
        id: 456,
        name: 'javascript-project',
        full_name: 'test-user/javascript-project',
        language: 'JavaScript',
        clone_url: 'https://github.com/test-user/javascript-project.git',
        ssh_url: 'git@github.com:test-user/javascript-project.git'
      )
    ]
  end

  def commits(_repository)
    [
      CommitData.new(
        sha: '0123456789abcdef0123456789abcdef01234567'
      )
    ]
  end

  def create_hook(_repository, _name, _config, _options = {}) end
end
