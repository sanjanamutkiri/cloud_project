# frozen_string_literal: true

module Api
  module V1
    module Auth
      class RegistrationsController < ApplicationController
        # POST /api/v1/auth/register
        # Register a new user
        def create
          user = User.new(registration_params)

          if user.save
            tokens = Jwt::Encoder.generate_tokens(user.id)
            render json: success_response(user, tokens), status: :created
          else
            render json: validation_error_response(user.errors), status: :unprocessable_entity
          end
        end

        private

        # Strong parameters for registration
        def registration_params
          params.permit(:username, :email, :password, :password_confirmation)
        end

        # Success response format
        def success_response(user, tokens)
          {
            status: 'success',
            message: 'User registered successfully',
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

        # Validation error response
        def validation_error_response(errors)
          error_messages = errors.full_messages.join(', ')
          error_code = determine_error_code(errors)

          {
            error: 'Validation Failed',
            message: error_messages,
            code: error_code,
            timestamp: Time.current.iso8601
          }
        end

        # Determine specific error code based on validation errors
        def determine_error_code(errors)
          return 'DUPLICATE_EMAIL' if errors[:email]&.any? { |msg| msg.include?('taken') }
          return 'DUPLICATE_USERNAME' if errors[:username]&.any? { |msg| msg.include?('taken') }

          'VALIDATION_ERROR'
        end
      end
    end
  end
end
