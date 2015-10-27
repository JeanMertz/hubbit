ENV['WEBHOOK_SECRET_TOKEN'] = 'secret'
ENV['GITHUB_SELF_NAME']     = 'blendle-hubbit-test'
ENV['SLACK_WEBHOOK_URL']    = 'http://localhost'
ENV['OCTOKIT_ACCESS_TOKEN'] ||= `pass show services/hubbit/octokit-access-token`.strip
