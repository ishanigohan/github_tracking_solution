# frozen_string_literal: true

module Api
  module V1
    class GithubController < ApplicationController
      include ErrorHandler

      def activity
        username = params.require(:username)

        service = Github::ActivityService.new(username)
        result  = service.fetch_activity

        render json: result, status: :ok
      rescue ActionController::ParameterMissing => e
        Rails.logger.warn("GithubController: missing param #{e.param}")
        render json: { error: "missing_param", message: e.message }, status: :bad_request
      rescue StandardError => e
        Rails.logger.error("GithubController#activity unexpected error: #{e.class} - #{e.message}")
        render json: { error: "internal_server_error" }, status: :internal_server_error
      end
    end
  end
end
