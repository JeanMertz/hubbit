# using `X_` will make Wercker pick up the environment variables, and strip out
# the prefix before exporting the variable inside the build environment.

X_OCTOKIT_ACCESS_TOKEN=$(pass show services/hubbit/blendle-hubbit/access-token)
X_QUAY_API_TOKEN=$(pass show services/hubbit/quay-api-token)
X_QUAY_PASSWORD=$(pass show services/hubbit/quay-password)
X_SLACK_WEBHOOK_URL=$(pass show services/hubbit/slack-webhook-url)
X_TRELLO_DEVELOPER_PUBLIC_KEY=$(pass show services/hubbit/trello/developer-public-key)
X_TRELLO_MEMBER_TOKEN=$(pass show services/hubbit/trello/member-token)
X_WEBHOOK_SECRET_TOKEN=$(pass show services/hubbit/webhook-secret-token)

X_HUBBIT_OCTOKIT_ACCESS_TOKEN_BASE64=$(printf "%s" "$X_OCTOKIT_ACCESS_TOKEN" | base64)
X_HUBBIT_SLACK_WEBHOOK_URL_BASE64=$(printf "%s" "$X_SLACK_WEBHOOK_URL" | base64)
X_HUBBIT_TRELLO_DEVELOPER_PUBLIC_KEY_BASE64=$(printf "%s" "$X_TRELLO_DEVELOPER_PUBLIC_KEY" | base64)
X_HUBBIT_TRELLO_MEMBER_TOKEN_BASE64=$(printf "%s" "$X_TRELLO_MEMBER_TOKEN" | base64)
X_HUBBIT_WEBHOOK_SECRET_TOKEN_BASE64=$(printf "%s" "$X_WEBHOOK_SECRET_TOKEN" | base64)

X_KUBERNETES_ADDRESS=$(pass show cattle/gke/default/address)
X_KUBERNETES_DEPLOY_AUTH=$(pass show services/gce/iam/kubernetes-deployer)

export X_APP_NAME=hubbit

export X_OCTOKIT_ACCESS_TOKEN
export X_QUAY_API_TOKEN
export X_QUAY_PASSWORD
export X_SLACK_WEBHOOK_URL
export X_TRELLO_DEVELOPER_PUBLIC_KEY
export X_TRELLO_MEMBER_TOKEN
export X_WEBHOOK_SECRET_TOKEN

export X_HUBBIT_OCTOKIT_ACCESS_TOKEN_BASE64
export X_HUBBIT_SLACK_WEBHOOK_URL_BASE64
export X_HUBBIT_TRELLO_DEVELOPER_PUBLIC_KEY_BASE64
export X_HUBBIT_TRELLO_MEMBER_TOKEN_BASE64
export X_HUBBIT_WEBHOOK_SECRET_TOKEN_BASE64

export X_KUBERNETES_ADDRESS
export X_KUBERNETES_DEPLOY_AUTH
export X_KUBERNETES_NAMESPACE="$X_APP_NAME-production"
