fail LoadError, 'missing: OCTOKIT_ACCESS_TOKEN' if ENV['OCTOKIT_ACCESS_TOKEN'].to_s.empty?

require './app'
run Hubbit::App.adapter
