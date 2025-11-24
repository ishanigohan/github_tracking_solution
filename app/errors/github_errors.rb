# frozen_string_literal: true

module GithubErrors
  class Error < StandardError; end
  class NotFound < Error; end
  class Unauthorized < Error; end

  class RateLimited < Error
    attr_reader :reset_at

    def initialize(msg = nil, reset_at = nil)
      super(msg)
      @reset_at = reset_at
    end
  end

  class ServiceError < Error; end
  class APIError < Error; end
  class Unauthorized < Error; end
end
