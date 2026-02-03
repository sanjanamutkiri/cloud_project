# frozen_string_literal: true

module Api
  module V1
    class ThresholdsController < ApplicationController
      before_action :authenticate_request

      # GET /api/v1/thresholds
      def index
        thresholds = Threshold.all_thresholds
        render json: success_response(thresholds), status: :ok
      end

      # POST /api/v1/thresholds
      def create
        update_thresholds
      end

      # PATCH /api/v1/thresholds
      def update
        update_thresholds
      end

      private

      # Handle both create and update operations
      def update_thresholds
        updated_thresholds = []

        ActiveRecord::Base.transaction do
          # Process each allowed metric type from parameters
          Threshold::METRIC_TYPES.each do |metric_type|
            next unless params[metric_type].present?

            threshold_params = params.require(metric_type).permit(:warning_level, :critical_level)
            threshold = Threshold.find_or_initialize_by(metric_type: metric_type)
            
            # Only update attributes that are present
            threshold.warning_level = threshold_params[:warning_level] if threshold_params[:warning_level].present?
            threshold.critical_level = threshold_params[:critical_level] if threshold_params[:critical_level].present?

            if threshold.save
              updated_thresholds << threshold
            else
              # If any validation fails, rollback formatted error response
              render json: error_response(threshold.errors.full_messages.join(', '), 'VALIDATION_ERROR'), status: :bad_request
              raise ActiveRecord::Rollback
            end
          end
        end

        # Render success if transactions committed and thresholds were updated
        if updated_thresholds.any?
          render json: success_response(updated_thresholds, 'Thresholds updated successfully'), status: :ok
        end
      end

      def success_response(data, message = 'Thresholds retrieved successfully')
        {
          status: 'success',
          message: message,
          data: {
            thresholds: data.as_json(only: [:id, :metric_type, :warning_level, :critical_level, :updated_at])
          }
        }
      end

      def error_response(message, code)
        {
          error: 'Invalid request',
          message: message,
          code: code,
          timestamp: Time.current.iso8601
        }
      end
    end
  end
end
