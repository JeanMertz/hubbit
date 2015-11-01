%w(
  OCTOKIT_ACCESS_TOKEN
  WEBHOOK_SECRET_TOKEN
  SLACK_WEBHOOK_URL
  GITHUB_SELF_NAME
).each { |env| fail LoadError, "missing: #{env}" if ENV[env].to_s.empty? }

require 'logger'
require 'bundler'
require 'sucker_punch'
Bundler.setup
$LOAD_PATH.unshift(File.join(__dir__, 'lib'))
$VERBOSE = nil

# :no-doc:
class CustomFormater < Logger::Formatter
  def call(_, time, _, msg)
    "#{time} - #{msg2str(msg)}\n"
  end
end

# Hubbit
#
# Automate all the GitHub things!
#
module Hubbit
  def self.log_output
    $stdout
  end

  def self.logger
    @logger ||= begin
      logger = Logger.new(log_output).tap do |log|
        log.progname = 'hubbit'
        log.formatter = CustomFormater.new
        log.level = Logger::DEBUG
      end

      SuckerPunch.logger = logger
      logger
    end
  end
end

require 'hubbit/resources/github_events'
