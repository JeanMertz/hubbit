# frozen_string_literal: true

require 'minitest/autorun'
require 'minitest/stub_const'
require 'minitest/mock'
require 'minitest/pride'

#
# Class Action provides a stub in which the relevant action file is evaluated.
#
class Action
  attr_reader :action_name

  def initialize(name)
    @action_name = name
    path = File.expand_path(File.join('actions', name + '.rb'))
    self.class.class_eval(File.read(path))
  end

  def services_team_name
    'services'
  end

  def repository_name
    'repo'
  end

  def issue_number
    0
  end

  def payload
    { a: 1 }
  end

  def hubbit_config
    {}
  end

  def configured_pr_size_labels
    {}
  end

  def pr_calculated_size
    nil
  end

  def gh
    @gh ||= Object.new
  end

  def inspect
    action_name
  end
end

TEST_DIR = __dir__
FIXTURE_DIR = File.expand_path('fixtures', TEST_DIR)

# :reek:UtilityFunction
def fixture(name)
  File.read(File.expand_path(name, FIXTURE_DIR))
end

ENV['JENKINS_USER_NAME'] = 'hubbit'
ENV['JENKINS_API_TOKEN'] = 'hubbit-api-token'
