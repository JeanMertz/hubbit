#!/bin/sh
set -aeu

GIT_COMMIT=$(git rev-parse --short @)

OCTOKIT_ACCESS_TOKEN=$(pass show services/hubbit/blendle-hubbit/access-token)
SLACK_WEBHOOK_URL=$(pass show services/hubbit/slack-webhook-url)
JENKINS_API_TOKEN=$(pass show services/hubbit/jenkins-api-token)
TRELLO_DEVELOPER_PUBLIC_KEY=$(pass show services/hubbit/trello/developer-public-key)
TRELLO_MEMBER_TOKEN=$(pass show services/hubbit/trello/member-token)
WEBHOOK_SECRET_TOKEN=$(pass show services/hubbit/webhook-secret-token)
RUBYGEMS_API_KEY=$(pass show services/hubbit/rubygems-api-key)
