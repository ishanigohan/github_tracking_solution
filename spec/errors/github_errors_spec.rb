# frozen_string_literal: true

require 'rails_helper'

RSpec.describe GithubErrors do
  it 'defines base Error class' do
    expect(GithubErrors::Error).to be < StandardError
  end

  describe GithubErrors::NotFound do
    it 'inherits from GithubErrors::Error' do
      expect(described_class).to be < GithubErrors::Error
    end
  end

  describe GithubErrors::RateLimited do
    it 'stores a reset_at timestamp' do
      t = Time.now + 3600
      error = described_class.new('rate limited', t)

      expect(error.reset_at).to eq(t)
      expect(error.message).to match(/rate limited/)
    end
  end

  describe GithubErrors::ServiceError do
    it 'inherits from GithubErrors::Error' do
      expect(described_class).to be < GithubErrors::Error
    end
  end
end
