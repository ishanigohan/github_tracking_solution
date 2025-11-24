# frozen_string_literal: true

class RepoActivitySerializer
  def self.serialize(repo_activity_array)
    repo_activity_array.map do |r|
      {
        repo: r[:repo],
        owner: r[:owner],
        owned: r[:owned],
        last_seen_at: r[:last_seen_at],
        top_events: r[:top_events]
      }
    end
  end
end
