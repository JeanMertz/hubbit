# using `X_` will make Wercker pick up the environment variables, and strip out
# the prefix before exporting the variable inside the build environment.

export X_OCTOKIT_ACCESS_TOKEN=$(pass show services/hubbit/blendle-hubbit/access-token)
export X_QUAY_API_TOKEN=$(pass show services/hubbit/quay-api-token)
export X_QUAY_PASSWORD=$(pass show services/hubbit/quay-password)
export X_SLACK_WEBHOOK_URL=$(pass show services/hubbit/slack-webhook-url)
export X_TRELLO_DEVELOPER_PUBLIC_KEY=$(pass show services/hubbit/trello/developer-public-key)
export X_TRELLO_MEMBER_TOKEN=$(pass show services/hubbit/trello/member-token)
export X_WEBHOOK_SECRET_TOKEN=$(pass show services/hubbit/webhook-secret-token)
export X_WERCKER_GIT_COMMIT=$(git rev-parse HEAD)

export X_HUBBIT_OCTOKIT_ACCESS_TOKEN_BASE64=$(printf "$X_OCTOKIT_ACCESS_TOKEN" | base64)
export X_HUBBIT_SLACK_WEBHOOK_URL_BASE64=$(printf "$X_SLACK_WEBHOOK_URL" | base64)
export X_HUBBIT_TRELLO_DEVELOPER_PUBLIC_KEY_BASE64=$(printf "$X_TRELLO_DEVELOPER_PUBLIC_KEY" | base64)
export X_HUBBIT_TRELLO_MEMBER_TOKEN_BASE64=$(printf "$X_TRELLO_MEMBER_TOKEN" | base64)
export X_HUBBIT_WEBHOOK_SECRET_TOKEN_BASE64=$(printf "$X_WEBHOOK_SECRET_TOKEN" | base64)

export X_KUBERNETES_ADDRESS=$(pass show cattle/gke/default-v2/address)
export X_KUBERNETES_CA_CERT="$(cat $BLENDLE_CONFIG_PATH/services/cattle/contexts/default/kubernetes/blendle-default-v2/ca.pem)"
export X_KUBERNETES_CLIENT_CERT="$(cat $BLENDLE_CONFIG_PATH/services/cattle/contexts/default/kubernetes/blendle-default-v2/client.pem)"
export X_KUBERNETES_CLIENT_KEY="$(pass show cattle/gke/default-v2/admin.key)"
export X_KUBERNETES_PASSWORD=$(pass show cattle/gke/default-v2/master_password)
