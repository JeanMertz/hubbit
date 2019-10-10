happyHackin {
  image = 'eu.gcr.io/bnl-blendle/hubbit:ci'
  buildImages = [
    [file: 'Dockerfile', tag: '{{fullGitRef}}'],
    [file: 'Dockerfile.ci', tag: 'ci', onBranch: 'master']
  ]

  deploymentEnvironments = [
    [name: 'production', cluster: 'blendle']
  ]
}
