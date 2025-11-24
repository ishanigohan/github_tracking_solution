# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Github::ActivityService, type: :service do
  let(:username) { 'octocat' }
  let(:client) { instance_double(GithubApiClient) }
  let(:service) { described_class.new(username, client: client) }

  describe '#fetch_activity' do
    context 'when GitHub returns valid events' do
      it 'returns a summary with counts' do
        events = [
          { 'type' => 'PushEvent' },
          { 'type' => 'PushEvent' },
          { 'type' => 'IssuesEvent' },
          { 'type' => 'UnknownEvent' }
        ]

        expect(client).to receive(:user_events).with(username).and_return(events)

        result = service.fetch_activity

        expect(result[:username]).to eq('octocat')
        expect(result[:total_events]).to eq(4)
        expect(result[:activity_breakdown]).to eq({
                                                    'PushEvent' => 2,
                                                    'IssuesEvent' => 1
                                                  })
      end
    end

    context 'when user is not found' do
      it 'returns an error' do
        expect(client).to receive(:user_events)
          .and_raise(GithubErrors::NotFound)

        result = service.fetch_activity

        expect(result[:error]).to eq('User not found')
      end
    end

    context 'when unauthorized' do
      it 'returns an error' do
        expect(client).to receive(:user_events)
          .and_raise(GithubErrors::Unauthorized)

        result = service.fetch_activity

        expect(result[:error]).to eq('Unauthorized access (GitHub API)')
      end
    end

    context 'when rate limited' do
      it 'returns rate limit details' do
        reset_time = Time.now + 60

        expect(client).to receive(:user_events)
          .and_raise(GithubErrors::RateLimited.new('Rate limited', reset_time))

        result = service.fetch_activity

        expect(result[:error]).to eq('Rate limited by GitHub')
        expect(result[:reset_at]).to eq(reset_time)
      end
    end

    context 'when GitHub server error occurs' do
      it 'returns a server error message' do
        expect(client).to receive(:user_events)
          .and_raise(GithubErrors::ServiceError)

        result = service.fetch_activity

        expect(result[:error]).to eq('GitHub internal server error')
      end
    end

    context 'when network fails' do
      it 'returns network error message' do
        expect(client).to receive(:user_events)
          .and_raise(GithubErrors::APIError.new('Network down'))

        result = service.fetch_activity

        expect(result[:error]).to eq('Network error: Network down')
      end
    end
  end
end
