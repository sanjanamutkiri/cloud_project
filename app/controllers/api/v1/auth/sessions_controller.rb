# frozen_string_literal: true

module Api
  module V1
    module Auth
      class SessionsController < ApplicationController
        before_action :authenticate_request, only: [:destroy]

        # POST /api/v1/auth/login
        # Authenticate user and generate tokens
        def create
          user = User.find_by(email: login_params[:email]&.downcase)

          if user&.authenticate(login_params[:password])
            tokens = Jwt::Encoder.generate_tokens(user.id)
            render json: success_response(user, tokens), status: :ok
          else
            render json: invalid_credentials_response, status: :unauthorized
          end
        end

        # POST /api/v1/auth/logout
        # Logout user (invalidate token)
        def destroy
          # Note: In this implementation, tokens remain valid until expiry
          # For production, implement token blacklist using JTI
          render json: logout_response, status: :ok
        end

        private

        # Strong parameters for login
        def login_params
          params.permit(:email, :password)
        end

        # Success response format
        def success_response(user, tokens)
          {
            status: 'success',
            message: 'Login successful',
            data: {
              user: user_data(user),
              tokens: tokens
            }
          }
        end

        # User data format
        def user_data(user)
          {
            id: user.id,
            username: user.username,
            email: user.email,
            role: 'user',
            created_at: user.created_at,
            updated_at: user.updated_at
          }
        end

        # Invalid credentials response
        def invalid_credentials_response
          {
            error: 'Unauthorized',
            message: 'Invalid email or password',
            code: 'INVALID_CREDENTIALS',
            timestamp: Time.current.iso8601
          }
        end

        # Logout success response
        def logout_response
          {
            status: 'success',
            message: 'Logout successful',
            data: {}
          }
        end
      end
    end
  end
end
