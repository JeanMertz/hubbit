# encoding: UTF-8
# frozen_string_literal: true

require 'rss'

Item = Struct.new(:title, :url, :date)

def trigger_if_event
  'cron.hourly'
end

def trigger_if_true
  recent_items.any?
end

def action
  recent_items.each do |item|
    slack.ping(message(item), channel: '#developers', unfurl_links: true)
  end
end

private

def message(item)
  "#{item.title}: #{item.url}"
end

def recent_items
  items.select do |item|
    item.date > Time.now - 3600 + 300 # 1 hour + 5 minutes leeway
  end
end

def items
  feed.items.map do |item|
    Item.new(item.title, item.link, item.pubDate)
  end
end

def feed
  RSS::Parser.parse(raw_feed)
rescue RSS::InvalidRSSError
  []
end

def raw_feed
  @raw_feed ||= Net::HTTP.get(URI.parse(feed_url))
rescue Excon::Error
  {}
end

def feed_url
  'https://www.rubytapas.com/feed/'
end
