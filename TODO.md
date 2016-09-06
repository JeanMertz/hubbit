# TODO

Thoughts and ideas to be implemented by _someone_ (feel free to create a PR!).

- [ ] **bug** Trello cards aren't moved to different list during the night

  (see `move_trello_cards_between_lists` action)

- [ ] auto-remove `wip` label once the pull request description has been filled.

  pre-req: <https://github.com/blog/2156-expanded-webhook-events>

- [ ] create Trello card with "bug" label if GitHub issue is created

  - configurables: label, list in which to add the card
  - on issue closure, move card to configurable list

- [ ] multiple-template support which can be triggered with `&templateName` in
  title.

- [ ] post new project cucumber Features to configurable channel when a PR is
  merged that contains new/updated scenarios.

- [ ] decouple action file names to config names. Instead, have an array of
      names that can be used in config files, allowing legacy names to stick
      around.

      example: `mention_trello_card_in_issues` becomes
      `mention_trello_card_in_issue_or_pull`, the file name can be renamed, and
      the file itself makes sure both names still work.
