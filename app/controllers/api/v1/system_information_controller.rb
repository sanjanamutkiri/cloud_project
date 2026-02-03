# frozen_string_literal: true

module Api
  module V1
    class SystemInformationController < ApplicationController
      before_action :authenticate_request

      def show
        info = SystemInformation.current
        # Always refresh on direct request to get latest uptime
        info.refresh!
        
        render json: {
          status: 'success',
          message: 'System information retrieved successfully',
          data: serialized_info(info)
        }, status: :ok
      end

      private

      def serialized_info(info)
        {
          id: info.id,
          hostname: info.hostname,
          architecture: info.architecture,
          cpu_model: info.cpu_model,
          total_memory: info.total_memory,
          total_memory_gb: info.total_memory_gb,
          total_cores: info.total_cores,
          uptime_seconds: info.uptime_seconds,
          uptime_days: info.uptime_days,
          uptime_formatted: info.uptime_formatted,
          created_at: info.created_at,
          updated_at: info.updated_at
        }
      end
    end
  end
end
