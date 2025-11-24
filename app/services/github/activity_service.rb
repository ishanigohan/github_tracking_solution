# frozen_string_literal: true

require "time"

module Github
  class ActivityService
    DEFAULT_MAX_EVENTS = 50
    DEFAULT_EVENT_TYPES = %w[
      PushEvent
      PullRequestEvent
      IssuesEvent
      IssueCommentEvent
      CreateEvent
      ForkEvent
      WatchEvent
    ].freeze

    def initialize(username, client: GithubApiClient.new)
      @username = username
      @client = client
    end

    def fetch_activity
      events = @client.user_events(@username)
      summarize_activity(events)
    rescue GithubErrors::NotFound
      { error: "User not found" }
    rescue GithubErrors::Unauthorized
      { error: "Unauthorized access (GitHub API)" }
    rescue GithubErrors::RateLimited => e
      {
        error: "Rate limited by GitHub",
        reset_at: e.reset_at
      }
    rescue GithubErrors::ServiceError
      { error: "GitHub internal server error" }
    rescue GithubErrors::APIError => e
      { error: "Network error: #{e.message}" }
    end

    private

    def summarize_activity(events)
      counts = Hash.new(0)

      events.each do |event|
        type = event["type"]
        next unless DEFAULT_EVENT_TYPES.include?(type)

        counts[type] += 1
      end

      {
        username: @username,
        total_events: events.count,
        activity_breakdown: counts
      }
    end
  end
end
