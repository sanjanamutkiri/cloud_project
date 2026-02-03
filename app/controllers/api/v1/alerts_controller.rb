# frozen_string_literal: true

module Api
  module V1
    class AlertsController < ApplicationController
      before_action :authenticate_request
      before_action :set_alert, only: [:resolve]

      # GET /api/v1/alerts
      def index
        @alerts = Alert.recent
        
        # Filtering
        @alerts = @alerts.where(alert_type: params[:alert_type]) if params[:alert_type].present?
        @alerts = @alerts.where(severity: params[:severity]) if params[:severity].present?
        @alerts = @alerts.where(is_resolved: params[:is_resolved]) if params[:is_resolved].present?

        # Pagination
        page = (params[:page] || 1).to_i
        per_page = (params[:per_page] || 20).to_i
        @alerts = @alerts.limit(per_page).offset((page - 1) * per_page)

        render json: {
          status: 'success',
          data: @alerts,
          meta: {
            page: page,
            per_page: per_page,
            total_count: @alerts.count # Approximate count of filtered set
          }
        }
      end

      # GET /api/v1/alerts/unresolved
      def unresolved
        @alerts = Alert.unresolved.recent
        
        # Pagination
        page = (params[:page] || 1).to_i
        per_page = (params[:per_page] || 20).to_i
        paginated_alerts = @alerts.limit(per_page).offset((page - 1) * per_page)

        render json: {
          status: 'success',
          data: paginated_alerts,
          meta: {
            page: page,
            per_page: per_page,
            total_unresolved_count: @alerts.count
          }
        }
      end

      # PATCH /api/v1/alerts/:id/resolve
      def resolve
        if @alert.is_resolved?
          return render json: { 
            status: 'error', 
            message: 'Alert is already resolved',
            code: 'ALREADY_RESOLVED'
          }, status: :unprocessable_entity
        end

        if @alert.resolve!
          render json: {
            status: 'success',
            message: 'Alert resolved successfully',
            data: @alert
          }
        else
          render json: {
            status: 'error',
            message: 'Failed to resolve alert',
            code: 'RESOLUTION_FAILED'
          }, status: :unprocessable_entity
        end
      end

      private

      def set_alert
        @alert = Alert.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: {
          status: 'error',
          message: 'Alert not found',
          code: 'NOT_FOUND'
        }, status: :not_found
      end
    end
  end
end
