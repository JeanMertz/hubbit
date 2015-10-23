require 'bundler'
Bundler.setup
$LOAD_PATH.unshift(File.join(__dir__, 'lib'))

# Hubbit
#
# Automate all the GitHub things!
#
module Hubbit
end

require 'hubbit/resource'
