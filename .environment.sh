# using `X_` will make Wercker pick up the environment variables, and strip out
# the prefix before exporting the variable inside the build environment.

export X_OCTOKIT_ACCESS_TOKEN=$(pass show services/hubbit/blendle-hubbit/access-token)
export X_QUAY_API_TOKEN=$(pass show services/hubbit/quay-api-token)
export X_QUAY_PASSWORD=$(pass show services/hubbit/quay-password)
export X_WERCKER_GIT_COMMIT=$(git rev-parse --short HEAD)

export X_HUBBIT_OCTOKIT_ACCESS_TOKEN_BASE64=$(echo "$X_OCTOKIT_ACCESS_TOKEN" | base64)
export X_HUBBIT_SLACK_WEBHOOK_URL_BASE64=$(pass show services/hubbit/slack-webhook-url | base64)
export X_HUBBIT_WEBHOOK_SECRET_TOKEN_BASE64=$(pass show services/hubbit/webhook-secret-token | base64)

export X_KUBERNETES_ADDRESS=$(pass show cattle/gke/default-v2/address)
export X_KUBERNETES_CA_CERT="$(cat $BLENDLE_CONFIG_PATH/services/cattle/contexts/default/kubernetes/blendle-default-v2/ca.pem)"
export X_KUBERNETES_CLIENT_CERT="$(cat $BLENDLE_CONFIG_PATH/services/cattle/contexts/default/kubernetes/blendle-default-v2/client.pem)"
export X_KUBERNETES_CLIENT_KEY="$(pass show cattle/gke/default-v2/admin.key)"
export X_KUBERNETES_PASSWORD=$(pass show cattle/gke/default-v2/master_password)
