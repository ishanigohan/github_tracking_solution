# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GithubApiClient do
  let(:client) { described_class.new }
  let(:username) { 'octocat' }
  let(:base_url) { "https://api.github.com/users/#{username}/events/public?page=1&per_page=100" }

  describe '#user_events' do
    it 'parses 200 OK' do
      stub_request(:get, base_url)
        .to_return(
          status: 200,
          body: [ { type: 'PushEvent', repo: { id: 1 }, created_at: '2020-01-01T00:00:00Z' } ].to_json,
          headers: { 'Content-Type' => 'application/json' }
        )

      events = client.user_events(username)
      expect(events).to be_an(Array)
      expect(events.first['type']).to eq('PushEvent')
    end

    it 'raises NotFound on 404' do
      stub_request(:get, 'https://api.github.com/users/nonexistent/events/public?page=1&per_page=100')
        .to_return(status: 404)

      expect do
        client.user_events('nonexistent')
      end.to raise_error(GithubErrors::NotFound)
    end

    it 'raises Unauthorized on 401' do
      stub_request(:get, base_url)
        .to_return(status: 401)

      expect do
        client.user_events(username)
      end.to raise_error(GithubErrors::Unauthorized)
    end

    it 'raises RateLimited when remaining=0' do
      stub_request(:get, base_url).to_return(
        status: 403,
        headers: {
          'X-RateLimit-Remaining' => '0',
          'X-RateLimit-Reset' => (Time.now.to_i + 60).to_s
        }
      )

      expect do
        client.user_events(username)
      end.to raise_error(GithubErrors::RateLimited)
    end

    it 'raises ServiceError on 500' do
      stub_request(:get, base_url)
        .to_return(status: 500)

      expect do
        client.user_events(username)
      end.to raise_error(GithubErrors::ServiceError)
    end

    it 'raises APIError on network failure' do
      stub_request(:get, base_url)
        .to_raise(Faraday::ConnectionFailed.new('Network down'))

      expect do
        client.user_events(username)
      end.to raise_error(GithubErrors::APIError)
    end
  end
end
