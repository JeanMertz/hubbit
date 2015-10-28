# Notify #developers Slack channel whenever the password-store master branch is
# updated.
#
module Action
  def trigger_if_event
    'push'
  end

  def trigger_if_true
    repository_name == 'blendle/password-store' && payload['ref'] == 'refs/heads/master'
  end

  def action
    slack.ping message, channel: '#developers'
  end

  private

  def message
    "Good #{day_period} everyone! I was just informed the [password store]" \
    "(https://github.com/blendle/password-store) was updated by #{pusher}. " \
    "Don't forget to update your local copy. _Happy Hackin'_"
  end

  def pusher_name
    @pusher_name ||= (
      user = gh.user(payload['pusher']['name'])
      user = user.name || user.login
      user.to_s.downcase.include?('koen') ? user : user.to_s.split.first
    )
  end
end
