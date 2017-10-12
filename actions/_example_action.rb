# frozen_string_literal: true

# This action adds a "size" label to each PR, to make it easier to decide which
# PR to quickly review, and which to save for later.

# Name of event to trigger this action on.
#
# Action triggers on all events if left undefined.
#
# see: https://developer.github.com/webhooks/#events
#
def trigger_if_event
  'github.pull_request'
end

# General method to prevent running the action if the method returns false.
#
# Trigger returns true by default if left undefined.
#
def trigger_if_true
  false
end

# REQUIRED method
#
# Called when executing your action. Your action script should start and end
# here.
#
def action
  gh.add_labels_to_an_issue(repository_name, issue_number, [issue_size_label])
end

#####
# All methods below this line are *custom methods*, these are not defined
# elsewhere, and are only relevant for this action, anything goes here, as
# long as you know how to write Ruby code.
#####

def issue_size_label
  case pr_complexity
  when 0..10    then 'size/XS'
  when 11..30   then 'size/S'
  when 31..100  then 'size/M'
  when 100..500 then 'size/L'
  else 'size/XL'
  end
end

def pr_complexity
  add = payload.dig('pull_request', 'additions').to_i
  del = payload.dig('pull_request', 'deletions').to_i

  add + del
end
