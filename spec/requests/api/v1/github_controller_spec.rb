# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Github Activity API', type: :request do
  let(:username) { 'octocat' }
  let(:client) { instance_double(GithubApiClient) }

  before do
    allow(GithubApiClient).to receive(:new).and_return(client)
  end

  describe 'GET /api/v1/github/:username/activity' do
    context 'when the request is valid' do
      let(:sample_events) do
        [
          { 'type' => 'PushEvent' },
          { 'type' => 'PushEvent' },
          { 'type' => 'IssuesEvent' }
        ]
      end

      before do
        allow(client).to receive(:user_events).with(username).and_return(sample_events)
      end

      it 'returns activity summary' do
        get "/api/v1/github/#{username}/activity"

        expect(response).to have_http_status(:ok)
      end
    end

    context 'when GitHub returns not found' do
      before do
        allow(client).to receive(:user_events).and_raise(GithubErrors::NotFound)
      end

      it 'returns 200 because service handles NotFound internally' do
        get "/api/v1/github/#{username}/activity"

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        expect(body['error']).to eq('User not found')
      end
    end

    context 'when unexpected error occurs' do
      before do
        allow(client).to receive(:user_events).and_raise(StandardError.new('boom'))
      end

      it 'returns 500' do
        get "/api/v1/github/#{username}/activity"
        expect(response).to have_http_status(:internal_server_error)
      end
    end
  end
end
