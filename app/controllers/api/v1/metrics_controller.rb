# frozen_string_literal: true

module Api
  module V1
    class MetricsController < ApplicationController
      before_action :authenticate_request

      # GET /api/v1/metrics/current
      # Get current system metrics
      def current
        metric = SystemMetric.current

        if metric
          render json: current_metric_response(metric), status: :ok
        else
          render json: not_found_response, status: :not_found
        end
      end

      # GET /api/v1/metrics
      # Get historical metrics with pagination and filtering
      def index
        metrics = SystemMetric.all

        # Apply date filtering
        if params[:start_date].present? && params[:end_date].present?
          begin
            start_date = Time.zone.parse(params[:start_date])
            end_date = Time.zone.parse(params[:end_date])
            metrics = metrics.between_dates(start_date, end_date)
          rescue ArgumentError => e
            return render json: invalid_date_response, status: :bad_request
          end
        end

        # Pagination
        page = [params[:page].to_i, 1].max
        limit = [[params[:limit].to_i, 1].max, 100].min
        limit = 50 if limit.zero?

        total = metrics.count
        total_pages = (total.to_f / limit).ceil

        metrics = metrics.order(created_at: :desc)
                        .offset((page - 1) * limit)
                        .limit(limit)

        render json: metrics_list_response(metrics, total, page, limit, total_pages), status: :ok
      end

      private

      # Current metric response
      def current_metric_response(metric)
        {
          status: 'success',
          message: 'Current metrics retrieved successfully',
          data: {
            metric: metric_data(metric)
          }
        }
      end

      # Metrics list response
      def metrics_list_response(metrics, total, page, limit, total_pages)
        {
          status: 'success',
          message: 'Metrics retrieved successfully',
          data: {
            metrics: metrics.map { |m| metric_data(m) },
            pagination: {
              total: total,
              page: page,
              limit: limit,
              total_pages: total_pages
            }
          }
        }
      end

      # Metric data format
      def metric_data(metric)
        {
          id: metric.id,
          cpu_usage: metric.cpu_usage,
          memory_usage: metric.memory_usage,
          network_in_bytes: metric.network_in_bytes,
          network_out_bytes: metric.network_out_bytes,
          created_at: metric.created_at
        }
      end

      # Not found response
      def not_found_response
        {
          error: 'Not Found',
          message: 'No metrics available',
          code: 'NO_METRICS',
          timestamp: Time.current.iso8601
        }
      end

      # Invalid date response
      def invalid_date_response
        {
          error: 'Bad Request',
          message: 'Invalid date format',
          code: 'INVALID_DATE_FORMAT',
          timestamp: Time.current.iso8601
        }
      end
    end
  end
end
