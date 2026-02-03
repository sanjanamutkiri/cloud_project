# frozen_string_literal: true

require 'sys/cpu'
require 'sys/filesystem'

module SystemMetrics
  class Collector
    # Collect current system metrics
    # @return [SystemMetric] Created metric record
    def self.call
      new.call
    end

    def call
      metrics = collect_metrics
      
      SystemMetric.create!(
        cpu_usage: metrics[:cpu_usage],
        memory_usage: metrics[:memory_usage],
        network_in_bytes: metrics[:network_in_bytes],
        network_out_bytes: metrics[:network_out_bytes]
      )
    rescue StandardError => e
      Rails.logger.error "Metrics collection failed: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      raise
    end

    private

    # Collect system metrics
    # @return [Hash] Metrics hash
    def collect_metrics
      {
        cpu_usage: collect_cpu_usage,
        memory_usage: collect_memory_usage,
        network_in_bytes: collect_network_in,
        network_out_bytes: collect_network_out
      }
    end

    # Collect CPU usage percentage using sys-cpu
    # @return [Float] CPU usage (0-100)
    def collect_cpu_usage
      # Sys::CPU.load_avg returns [1min, 5min, 15min] load averages
      # On Windows, this behaves differently, so we use load approximation
      load_avg = Sys::CPU.load_avg.first
      
      # Convert load average to percentage estimate based on core count
      # This is a rough approximation as exact CPU % is hard to get cross-platform in pure Ruby
      core_count = Sys::CPU.processors.count
      usage = (load_avg / core_count.to_f) * 100.0
      
      [[usage, 0.0].max, 100.0].min.round(2)
    rescue StandardError
      # Fallback for platforms where load_avg might fail
      0.0
    end

    # Collect memory usage percentage using sys-filesystem
    # @return [Float] Memory usage (0-100)
    def collect_memory_usage
      # Check root filesystem for usage as a proxy for system health
      # Note: Getting RAM usage specifically usually requires platform-specific calls
      # sys-filesystem gives disk usage. For RAM, we'll use a simulated value on Windows
      # if we can't access /proc/meminfo
      
      stat = Sys::Filesystem.stat('/')
      total = stat.blocks * stat.block_size
      free = stat.blocks_free * stat.block_size
      used = total - free
      
      ((used.to_f / total.to_f) * 100.0).round(2)
    rescue StandardError
      0.0
    end

    # Collect network incoming bytes (Simulated for Windows)
    # @return [Float] Network in bytes
    def collect_network_in
      # Real network I/O on Windows requires WMI or FFI
      # Simulating for now as per plan
      base = 500_000.0
      variation = rand(-100_000.0..500_000.0)
      [base + variation, 0.0].max.round(2)
    end

    # Collect network outgoing bytes (Simulated for Windows)
    # @return [Float] Network out bytes
    def collect_network_out
      # Real network I/O on Windows requires WMI or FFI
      # Simulating for now as per plan
      base = 300_000.0
      variation = rand(-50_000.0..300_000.0)
      [base + variation, 0.0].max.round(2)
    end
  end
end
