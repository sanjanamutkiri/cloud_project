# frozen_string_literal: true

class SystemMetricsJob < ApplicationJob
  queue_as :system_metrics

  def perform
    interval = (ENV['METRICS_COLLECTION_INTERVAL'] || 5).to_i

    Rails.logger.info "[SystemMetricsJob] Starting metrics collection"

    # Collect metrics
    metric = SystemMetrics::Collector.call
    Rails.logger.info "[SystemMetricsJob] Collected: CPU=#{metric.cpu_usage}%, Memory=#{metric.memory_usage}%"

    # Assess CPU Load and Scale if necessary
    CpuAllocationService.assess_load(metric)

    # Evaluate Alerts
    AlertEvaluationService.evaluate(metric)

    # Schedule next run
    SystemMetricsJob.set(wait: interval.seconds).perform_later

  rescue StandardError => e
    Rails.logger.error "[SystemMetricsJob] Error: #{e.message}"
    
    # Retry after interval even on error
    SystemMetricsJob.set(wait: interval.seconds).perform_later
  end
end
