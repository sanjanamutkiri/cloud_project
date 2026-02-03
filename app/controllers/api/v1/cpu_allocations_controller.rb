# frozen_string_literal: true

module Api
  module V1
    class CpuAllocationsController < ApplicationController
      before_action :authenticate_request

      # GET /api/v1/cpu-allocation
      def show
        allocation = CpuAllocation.current
        render json: success_response(allocation)
      end

      # POST /api/v1/cpu-allocation
      # Full reset/update of allocation
      def create
        allocation = CpuAllocation.current

        if allocation.update(allocation_params)
          render json: success_response(allocation, 'CPU allocation updated successfully')
        else
          render json: error_response(allocation.errors.full_messages.join(', ')), status: :bad_request
        end
      end

      # PATCH /api/v1/cpu-allocation
      # Partial update
      def update
        allocation = CpuAllocation.current

        if allocation.update(allocation_params)
          render json: success_response(allocation, 'CPU allocation updated successfully')
        else
          render json: error_response(allocation.errors.full_messages.join(', ')), status: :bad_request
        end
      end

      private

      def allocation_params
        params.require(:cpu_allocation).permit(:allocated_cores)
      end

      def success_response(allocation, message = 'CPU allocation retrieved successfully')
        {
          status: 'success',
          message: message,
          data: {
            id: allocation.id,
            total_cores: allocation.total_cores,
            allocated_cores: allocation.allocated_cores,
            reason: allocation.reason,
            updated_at: allocation.updated_at
          }
        }
      end

      def error_response(message)
        {
          status: 'error',
          message: message,
          code: 'INVALID_ALLOCATION'
        }
      end
    end
  end
end
