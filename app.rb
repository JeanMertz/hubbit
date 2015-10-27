require 'logger'
require 'bundler'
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
    @logger ||= Logger.new(log_output).tap do |log|
      log.progname = 'hubbit'
      log.formatter = CustomFormater.new
    end
  end
end

require 'hubbit/resource'
