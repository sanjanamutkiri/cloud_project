# frozen_string_literal: true

module Authentication
  class AuthenticateRequest
    # Initialize with request headers
    # @param headers [Hash] Request headers
    def initialize(headers = {})
      @headers = headers
    end

    # Authenticate the request and return current user
    # @return [User, nil] Current user or nil if authentication fails
    def call
      user
    end

    private

    attr_reader :headers

    # Extract and decode user from token
    # @return [User, nil] User object or nil
    def user
      @user ||= User.find_by(id: decoded_token&.dig(:user_id)) if decoded_token
    end

    # Decode the JWT token
    # @return [Hash, nil] Decoded token payload or nil
    def decoded_token
      @decoded_token ||= Jwt::Decoder.decode(token)
    end

    # Extract token from Authorization header
    # @return [String, nil] JWT token or nil
    def token
      return nil unless headers['Authorization'].present?

      # Expected format: "Bearer <token>"
      headers['Authorization'].split(' ').last
    end
  end
end
