# frozen_string_literal: true

module ErrorHandler
  extend ActiveSupport::Concern

  included do
    rescue_from StandardError, with: :handle_internal_error
  end

  private

  def handle_internal_error(exception)
    Rails.logger.error("#{controller_name}##{action_name} unexpected error: #{exception.class} #{exception.message}")
    render json: { error: "internal_server_error" }, status: :internal_server_error
  end
end
