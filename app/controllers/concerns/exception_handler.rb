# frozen_string_literal: true

module ExceptionHandler
  extend ActiveSupport::Concern

  included do
    # Handle record not found errors
    rescue_from ActiveRecord::RecordNotFound do |e|
      render_error('Resource not found', 'RECORD_NOT_FOUND', :not_found)
    end

    # Handle validation errors
    rescue_from ActiveRecord::RecordInvalid do |e|
      render_error(e.record.errors.full_messages.join(', '), 'VALIDATION_ERROR', :unprocessable_entity)
    end

    # Handle JWT decode errors
    rescue_from JWT::DecodeError do |e|
      render_error('Invalid token', 'INVALID_TOKEN', :unauthorized)
    end

    # Handle JWT expired signature
    rescue_from JWT::ExpiredSignature do |e|
      render_error('Token has expired', 'TOKEN_EXPIRED', :unauthorized)
    end
  end

  private

  # Render standardized error response
  # @param message [String] Human-readable error message
  # @param code [String] Error code
  # @param status [Symbol] HTTP status symbol
  def render_error(message, code, status)
    json_response = {
      error: status.to_s.titleize.gsub(' ', ''),
      message: message,
      code: code,
      timestamp: Time.current.iso8601
    }
    render json: json_response, status: status
  end
end
