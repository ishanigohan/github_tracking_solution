# frozen_string_literal: true

class GithubApiClient
  BASE_URL = "https://api.github.com"
  USER_AGENT = "github-activity-app"

  def initialize
    @conn = Faraday.new(url: BASE_URL) do |f|
      f.request :json
      f.response :json, content_type: /\bjson$/
    end
  end

  def user_events(username)
    path = "/users/#{username}/events/public"
    get_json(path, page: 1, per_page: 100)
  end

  private

  def get_json(path, params = {})
    resp = @conn.get(path, params) do |req|
      req.headers["Accept"] = "application/vnd.github+json"
      req.headers["User-Agent"] = USER_AGENT
    end

    case resp.status
    when 200
      resp.body

    when 404
      raise GithubErrors::NotFound, "User not found"

    when 401
      raise GithubErrors::Unauthorized, "Invalid or missing credentials"

    when 429, 403
      remaining = resp.headers["x-ratelimit-remaining"].to_i
      if remaining.zero?
        reset = Time.at(resp.headers["x-ratelimit-reset"].to_i)
        raise GithubErrors::RateLimited.new("Rate limit exceeded", reset)
      end

    when 500..599
      raise GithubErrors::ServiceError, "GitHub server error #{resp.status}"
    end

    resp.body
  rescue Faraday::ConnectionFailed, Faraday::TimeoutError => e
    raise GithubErrors::APIError, e.message
  end
end
