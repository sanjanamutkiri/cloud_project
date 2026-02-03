# frozen_string_literal: true

module Jwt
  class Encoder
    # Secret key for JWT signing
    SECRET_KEY = Rails.application.credentials.secret_key_base

    # Token expiry times
    ACCESS_TOKEN_EXPIRY = 1.hour.to_i
    REFRESH_TOKEN_EXPIRY = 7.days.to_i

    class << self
      # Generate access token
      # @param user_id [Integer] The user ID to encode in the token
      # @return [String] JWT access token
      def access_token(user_id)
        encode(user_id, ACCESS_TOKEN_EXPIRY)
      end

      # Generate refresh token
      # @param user_id [Integer] The user ID to encode in the token
      # @return [String] JWT refresh token
      def refresh_token(user_id)
        encode(user_id, REFRESH_TOKEN_EXPIRY)
      end

      # Generate both access and refresh tokens
      # @param user_id [Integer] The user ID to encode in the tokens
      # @return [Hash] Hash containing access_token, refresh_token, token_type, and expires_in
      def generate_tokens(user_id)
        {
          access_token: access_token(user_id),
          refresh_token: refresh_token(user_id),
          token_type: 'Bearer',
          expires_in: ACCESS_TOKEN_EXPIRY
        }
      end

      private

      # Encode payload into JWT
      # @param user_id [Integer] The user ID
      # @param expiry [Integer] Expiry time in seconds
      # @return [String] Encoded JWT token
      def encode(user_id, expiry)
        payload = {
          user_id: user_id,
          jti: SecureRandom.uuid,
          exp: Time.now.to_i + expiry
        }
        JWT.encode(payload, SECRET_KEY, 'HS256')
      end
    end
  end
end
