# frozen_string_literal: true

module Api
  module V1
    module Auth
      class PasswordsController < ApplicationController
        before_action :authenticate_request

        # PATCH /api/v1/auth/password/change
        # Change user password
        def update
          unless current_user.authenticate(password_params[:current_password])
            return render json: invalid_current_password_response, status: :unauthorized
          end

          if password_params[:new_password] != password_params[:password_confirmation]
            return render json: password_mismatch_response, status: :unprocessable_entity
          end

          if current_user.update(password: password_params[:new_password])
            render json: success_response, status: :ok
          else
            render json: validation_error_response(current_user.errors), status: :unprocessable_entity
          end
        end

        private

        # Strong parameters for password change
        def password_params
          params.permit(:current_password, :new_password, :password_confirmation)
        end

        # Success response
        def success_response
          {
            status: 'success',
            message: 'Password changed successfully',
            data: {}
          }
        end

        # Invalid current password response
        def invalid_current_password_response
          {
            error: 'Unauthorized',
            message: 'Current password is incorrect',
            code: 'INVALID_CURRENT_PASSWORD',
            timestamp: Time.current.iso8601
          }
        end

        # Password mismatch response
        def password_mismatch_response
          {
            error: 'Validation Failed',
            message: 'New password and confirmation do not match',
            code: 'PASSWORD_MISMATCH',
            timestamp: Time.current.iso8601
          }
        end

        # Validation error response
        def validation_error_response(errors)
          {
            error: 'Validation Failed',
            message: errors.full_messages.join(', '),
            code: 'VALIDATION_ERROR',
            timestamp: Time.current.iso8601
          }
        end
      end
    end
  end
end
