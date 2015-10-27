ENV['WEBHOOK_SECRET_TOKEN'] = 'secret'

require 'rack/test'
require 'test/unit/assertions'
# require 'mocha'
require_relative '../../app'

def app
  Hubbit::App.adapter
end

World(Rack::Test::Methods)
World(Test::Unit::Assertions)
require 'mocha/test_unit'
require 'mocha/api'

World(Mocha::API)

Before do
  mocha_setup
end

After do
  begin
    mocha_verify
  ensure
    TESTLOG.rewind
    mocha_teardown
  end
end

TESTLOG = StringIO.new
def Hubbit.log_output
  TESTLOG
end
