# frozen_string_literal: true

module Jwt
  class Decoder
    # Secret key for JWT verification
    SECRET_KEY = Rails.application.credentials.secret_key_base

    class << self
      # Decode and verify JWT token
      # @param token [String] The JWT token to decode
      # @return [Hash, nil] Decoded payload or nil if invalid
      def decode(token)
        return nil if token.blank?

        body = JWT.decode(token, SECRET_KEY, true, { algorithm: 'HS256' })[0]
        HashWithIndifferentAccess.new(body)
      rescue JWT::DecodeError, JWT::ExpiredSignature => e
        Rails.logger.error "JWT Decode Error: #{e.message}"
        nil
      end

      # Decode token and extract user_id
      # @param token [String] The JWT token
      # @return [Integer, nil] User ID or nil if invalid
      def user_id_from_token(token)
        decoded = decode(token)
        decoded&.dig(:user_id)
      end
    end
  end
end
