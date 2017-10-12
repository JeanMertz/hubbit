# frozen_string_literal: true

require 'rack/test'
require 'test/unit/assertions'
require 'mocha/test_unit'
require 'mocha/api'

World(Rack::Test::Methods)
World(Test::Unit::Assertions)
World(Mocha::API)

Before { mocha_setup }

After do
  begin
    mocha_verify
  ensure
    mocha_teardown
  end
end
