# frozen_string_literal: true

require 'webmock'
require 'vcr'

VCR.configure do |c|
  c.cassette_library_dir = 'features/fixtures/cassettes'
  c.hook_into :webmock
  c.default_cassette_options = {
    match_requests_on: %i[method host path],
    decode_compressed_response: true,
    record: (ENV['CI'] ? :none : :new_episodes),
    allow_unused_http_interactions: false
  }
  c.allow_http_connections_when_no_cassette = false
  c.filter_sensitive_data('<OCTOKIT_ACCESS_TOKEN>') { ENV['OCTOKIT_ACCESS_TOKEN'] }

  %w[X-Ratelimit-Limit
     X-Ratelimit-Remaining
     X-Ratelimit-Reset
     X-Served-By
     X-Github-Request-Id
     Date
     Etag
     X-Trello-Version
     X-Server-Time
     User-Agent
     X-Iinfo].each do |header|
       c.filter_sensitive_data("<#{header}>") { |i| i.response.headers[header].to_a.first }
       c.filter_sensitive_data("<#{header}>") { |i| i.request.headers[header].to_a.first }
     end

  bin2ascii = lambda do |value|
    value.force_encoding('us-ascii') if value.encoding.name == 'ASCII-8BIT'

    value
  end

  normalize_headers = lambda do |headers|
    headers.dup.each do |key, value|
      if key.encoding.name == 'ASCII-8BIT'
        old_key = key
        key = bin2ascii.call(key.dup)
        headers.delete(old_key)
        headers[key] = value
      end

      Array(value).each { |v| bin2ascii.call(v) }
      headers[key] = value[0] if value.respond_to?(:size) && value.size < 2
    end
  end

  c.before_record do |i|
    if Array(i.response.headers['Content-Encoding']).first == 'gzip'
      body = StringIO.new(i.response.body)
      i.response.body = Zlib::GzipReader.new(body, encoding: 'ASCII-8BIT').read
      i.response.update_content_length_header
      i.response.headers.delete 'Content-Encoding'
    end

    type, charset = Array(i.response.headers['Content-Type']).join(',').split(';').map(&:strip)

    i.response.headers.delete 'Set-Cookie'

    if (encoding = charset[/charset=(\S+)/, 1])
      i.response.body.force_encoding(encoding)
    end

    bin2ascii.call(i.response.status.message)

    if type =~ %r{[/+]json$} || type == 'text/javascript'
      begin
        data = JSON.parse i.response.body
      rescue
        warn "VCR: JSON parse error for Content-type #{type}"
      else
        i.response.body = JSON.pretty_generate data
        i.response.update_content_length_header
      end
    end

    normalize_headers.call(i.request.headers)
    normalize_headers.call(i.response.headers)
  end
end

VCR.cucumber_tags do |t|
  t.tag '@vcr', use_scenario_name: true
end
