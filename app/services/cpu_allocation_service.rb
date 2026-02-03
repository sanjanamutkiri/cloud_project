# frozen_string_literal: true

class CpuAllocationService
  # Configuration constants (fetched from ENV with safe defaults)
  SCALE_INCREMENT = (ENV['CPU_SCALE_INCREMENT'] || 1).to_i
  SCALE_DECREMENT = (ENV['CPU_SCALE_DECREMENT'] || 1).to_i
  MIN_CORES = (ENV['CPU_MIN_ALLOCATED_CORES'] || 1).to_i
  MAX_CORES = (ENV['CPU_MAX_ALLOCATED_CORES'] || 8).to_i

  # Trigger autoscaling assessment
  # @param metric [SystemMetric] The latest system metric record
  def self.assess_load(metric)
    new(metric).assess
  end

  def initialize(metric)
    @metric = metric
    @current_allocation = CpuAllocation.current
  end

  # Evaluate current load against DB thresholds and scale resources
  def assess
    # 1. Fetch live thresholds for all types
    cpu_threshold = Threshold.for_metric('cpu')
    mem_threshold = Threshold.for_metric('memory')
    net_threshold = Threshold.for_metric('network')

    unless cpu_threshold && mem_threshold && net_threshold
      Rails.logger.warn "[Autoscaling] Missing one or more thresholds. Skipping assessment."
      return
    end

    # 2. Analyze metrics
    cpu_val = @metric.cpu_usage
    mem_val = @metric.memory_usage
    net_val = [@metric.network_in_bytes, @metric.network_out_bytes].max

    # 3. Determine Scaling Action
    # Rule 1: ANY metric > Critical -> Scale UP Aggressively (+2)
    is_cpu_crit = cpu_val >= cpu_threshold.critical_level
    is_mem_crit = mem_val >= mem_threshold.critical_level
    is_net_crit = net_val >= net_threshold.critical_level

    if is_cpu_crit || is_mem_crit || is_net_crit
      reason_details = []
      reason_details << "CPU(#{cpu_val}%)" if is_cpu_crit
      reason_details << "MEM(#{mem_val}%)" if is_mem_crit
      reason_details << "NET(#{net_val})" if is_net_crit
      
      scale_up_aggressively(reason_details.join(', '))
      return
    end

    # Rule 2: ALL metrics < Warning -> Scale DOWN Safely
    is_cpu_safe = cpu_val < cpu_threshold.warning_level
    is_mem_safe = mem_val < mem_threshold.warning_level
    is_net_safe = net_val < net_threshold.warning_level

    if is_cpu_safe && is_mem_safe && is_net_safe
      scale_down_safely
      return
    end

    # Rule 3: Buffer Zone (Between Warning and Critical) -> No Action
    Rails.logger.debug "[Autoscaling] Load stable (Buffer Zone). No change."
  end

  private

  # Scale UP always by 2 (even count) as requested
  def scale_up_aggressively(details)
    current = @current_allocation.allocated_cores
    increment = 2
    new_count = [current + increment, MAX_CORES].min
    
    if new_count != current
      reason = "Critical Load detected [#{details}]. Scaled UP by #{increment}."
      update_allocation(new_count, reason)
    end
  end

  # Scale DOWN by configured decrement (default 1)
  def scale_down_safely
    current = @current_allocation.allocated_cores
    decrement = SCALE_DECREMENT
    new_count = [current - decrement, MIN_CORES].max
    
    if new_count != current
      reason = "All metrics safe (< Warning). Scaled DOWN by #{decrement}."
      update_allocation(new_count, reason)
    else
      Rails.logger.debug "[Autoscaling] safe but at min cores."
    end
  end

  # Persist the new allocation state
  def update_allocation(new_cores, reason)
    @current_allocation.update!(
      allocated_cores: new_cores,
      reason: reason
    )
    Rails.logger.info "[Autoscaling] UPDATED: #{reason} New Allocation: #{new_cores}"
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "[Autoscaling] Failed to update allocation: #{e.message}"
  end
end
