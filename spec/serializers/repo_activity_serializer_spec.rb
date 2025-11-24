# frozen_string_literal: true

require 'rails_helper'

RSpec.describe RepoActivitySerializer do
  describe '.serialize' do
    it 'serializes a list of repo activity hashes' do
      input = [
        {
          repo: 'octocat/repo1',
          owner: 'octocat',
          owned: true,
          last_seen_at: '2025-01-01T00:00:00Z',
          top_events: [
            { type: 'commit', count: 5 },
            { type: 'merge', count: 2 }
          ]
        }
      ]

      json = described_class.serialize(input)

      expect(json).to be_an(Array)
      expect(json.first[:repo]).to eq('octocat/repo1')
      expect(json.first[:owned]).to eq(true)
      expect(json.first[:top_events].first[:type]).to eq('commit')
    end

    it 'handles an empty array' do
      expect(described_class.serialize([])).to eq([])
    end

    it 'handles missing optional fields gracefully' do
      input = [
        {
          repo: 'octocat/repo2',
          owner: 'octocat',
          owned: false,
          last_seen_at: nil,
          top_events: []
        }
      ]

      json = described_class.serialize(input)
      expect(json.first[:last_seen_at]).to be_nil
      expect(json.first[:top_events]).to eq([])
    end
  end
end
