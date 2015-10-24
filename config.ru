required_envs = %w(
  OCTOKIT_ACCESS_TOKEN
  WEBHOOK_SECRET_TOKEN
  SLACK_WEBHOOK_URL
  GITHUB_SELF_NAME
)

required_envs.each { |env| fail LoadError, "missing: #{env}" if ENV[env].to_s.empty? }

require './app'
run Hubbit::App.adapter
