# frozen_string_literal: true

module Api
  module V1
    module Auth
      class ProfilesController < ApplicationController
        before_action :authenticate_request

        # GET /api/v1/auth/profile
        # Get current user profile
        def show
          render json: profile_response, status: :ok
        end

        # PATCH /api/v1/auth/profile
        # Update current user profile
        def update
          if current_user.update(profile_params)
            render json: profile_response, status: :ok
          else
            render json: validation_error_response(current_user.errors), status: :unprocessable_entity
          end
        end

        private

        # Strong parameters for profile update
        def profile_params
          params.permit(:username)
        end

        # Profile response format
        def profile_response
          {
            status: 'success',
            message: 'Profile retrieved successfully',
            data: {
              user: user_data(current_user)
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

        # Determine specific error code
        def determine_error_code(errors)
          return 'DUPLICATE_USERNAME' if errors[:username]&.any? { |msg| msg.include?('taken') }

          'VALIDATION_ERROR'
        end
      end
    end
  end
end
