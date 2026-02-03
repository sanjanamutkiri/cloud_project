# frozen_string_literal: true

# Auto-start SystemMetricsJob after Rails initialization
# Only in development and production environments

Rails.application.config.after_initialize do
  unless Rails.env.test?
    Rails.logger.info "[SystemMetricsJob] Auto-starting metrics collection job..."
    SystemMetricsJob.perform_later
  end
end
