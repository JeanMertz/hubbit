happyHackin {
  image = 'eu.gcr.io/bnl-blendle/hubbit:ci'
  deployToNewCluster = true
  buildImages = [
    [file: 'Dockerfile'],
    [file: 'Dockerfile.ci', tag: 'ci', onBranch: 'master']
  ]
}
