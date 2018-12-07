# frozen_string_literal: true

require 'rugged'

module Git
  CREDENTIALS = Rugged::Credentials::UserPassword.new(
    username: ENV['GITHUB_SELF_NAME'],
    password: ENV['OCTOKIT_ACCESS_TOKEN']
  )

  # :reek:TooManyMethods
  # Repository represents a locally checked-out repository
  class Repository
    attr_reader :name, :workdir, :gh

    # rubocop:disable Naming/UncommunicativeMethodParamName
    def initialize(name:, workdir:, gh:)
      @name = name
      @workdir = workdir
      @gh = gh

      fetch
    end
    # rubocop:enable Naming/UncommunicativeMethodParamName

    def fetch
      repo.fetch('origin', credentials: CREDENTIALS)
    end

    def exists?(ref)
      repo.rev_parse(ref)
      true
    rescue Rugged::ReferenceError
      false
    end

    def checkout(ref)
      repo.create_branch(ref, 'HEAD') unless exists?(ref)

      repo.checkout(ref, strategy: %i[force
                                      remove_untracked
                                      remove_ignored
                                      recreate_missing])

      self
    end

    def execute(cmd)
      Dir.chdir(path) { `#{cmd}` }

      self
    end

    def modified?(file)
      repo.status(file).include?(:worktree_modified)
    rescue Rugged::InvalidError
      false
    end

    def stage(file)
      index.add(file)
      index.write

      self
    end

    def commit(message:)
      target  = repo.head.target
      author  = { email: 'service@blendle.com', name: 'Hubbit', time: Time.now }
      options = {
        tree: index.write_tree,
        author: author,
        comitter: author,
        message: message,
        parents: [target],
        update_ref: 'HEAD'
      }

      Rugged::Commit.create(repo, options)

      self
    end

    def push
      gh.create_ref(name, head_ref, branches['origin/master'].target_id)
      fetch

      branch.upstream = remote_branch
      remote.push([head_ref], credentials: CREDENTIALS)
    end

    def index
      repo.index
    end

    def branch
      branches[branch_name]
    end

    def head_ref
      repo.head.name
    end

    def branch_name
      head_ref.sub('refs/heads/', '')
    end

    def remote_branch
      branches[File.join(remote.name, branch_name)]
    end

    def remote
      repo.remotes['origin']
    end

    def branches
      repo.branches
    end

    def repo
      @repo ||= begin
                  Rugged::Repository.new(path)
                rescue StandardError
                  FileUtils.rm_rf(path)
                  Rugged::Repository.clone_at(github_url, path, credentials: CREDENTIALS)
                end
    end

    def path
      File.join(workdir, 'repo', name)
    end

    def github_url
      "https://github.com/#{name}"
    end
  end
end
