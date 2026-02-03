# frozen_string_literal: true

class AlertEvaluationService
  def self.evaluate(metric)
    new(metric).evaluate
  end

  def initialize(metric)
    @metric = metric
    @created_alerts = []
  end

  def evaluate
    # Fetch all thresholds once
    cpu_thresh = Threshold.for_metric('cpu')
    mem_thresh = Threshold.for_metric('memory')
    net_thresh = Threshold.for_metric('network')

    # Evaluate each metric type
    evaluate_metric('CPU', @metric.cpu_usage, cpu_thresh) if cpu_thresh
    evaluate_metric('MEMORY', @metric.memory_usage, mem_thresh) if mem_thresh
    
    # Network is usually Max(In, Out) or specific. Assuming Max based on typical alerting.
    # Requirement doesn't specify which net metric, but standard is max utilization.
    net_val = [@metric.network_in_bytes, @metric.network_out_bytes].max
    evaluate_metric('NETWORK', net_val, net_thresh) if net_thresh

    @created_alerts
  end

  private

  def evaluate_metric(type_prefix, value, threshold)
    return unless value && threshold

    # Check Critical first (higher priority)
    if value >= threshold.critical_level
      create_alert(type_prefix, 'CRITICAL', 'critical', value, threshold.critical_level)
    elsif value >= threshold.warning_level
      create_alert(type_prefix, 'WARNING', 'warning', value, threshold.warning_level)
    end
  end

  def create_alert(type_prefix, level_suffix, severity, value, threshold_val)
    alert_type = "#{type_prefix}_#{level_suffix}"
    
    # Deduplication: 
    # Optional: Check if we just created this alert recently? 
    # Requirement: "Alerts are created only when a metric crosses a threshold" 
    # implies creating it every time it's detected.
    
    message = format_message(type_prefix, value, severity, threshold_val)

    alert = Alert.create!(
      alert_type: alert_type,
      severity: severity,
      metric_value: value,
      threshold_value: threshold_val,
      message: message,
      is_resolved: false
    )
    
    @created_alerts << alert
    Rails.logger.info "[AlertSystem] Generated #{alert_type}: #{message}"
  end

  def format_message(type, val, sev, thresh)
    "#{type} usage at #{val}% exceeded #{sev} threshold of #{thresh}%"
  end
end
