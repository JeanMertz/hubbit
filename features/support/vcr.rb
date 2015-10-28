require 'vcr'

VCR.configure do |c|
  c.cassette_library_dir = 'features/fixtures/cassettes'
  c.hook_into :webmock
  c.default_cassette_options = {
    match_requests_on: %i(method host path),
    decode_compressed_response: true,
    record: (ENV['CI'] ? :none : :new_episodes),
    allow_unused_http_interactions: false
  }
  c.allow_http_connections_when_no_cassette = false
  c.filter_sensitive_data('<OCTOKIT_ACCESS_TOKEN>') { ENV['OCTOKIT_ACCESS_TOKEN'] }

  %w(X-Ratelimit-Limit
     X-Ratelimit-Remaining
     X-Ratelimit-Reset
     X-Served-By
     X-Github-Request-Id
     Date
     Etag).each do |header|
       c.filter_sensitive_data("<#{header}>") { |i| i.response.headers[header].to_a.first }
     end
end

VCR.cucumber_tags do |t|
  t.tag '@vcr', use_scenario_name: true
end
