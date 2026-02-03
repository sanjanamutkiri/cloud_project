# frozen_string_literal: true

class SystemInformation < ApplicationRecord
  # Validations
  validates :hostname, presence: true
  validates :cpu_model, presence: true
  validates :architecture, presence: true
  validates :total_cores, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :total_memory, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :uptime_seconds, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  # Class methods
  class << self
    # Get current system information (singleton pattern)
    # @return [SystemInformation] System info record
    def current
      info = first_or_initialize
      # Refresh data if record is new or hasn't been updated recently
      info.refresh! if info.new_record?
      info
    end
  end

  # Instance methods

  # Refresh data from collector service
  def refresh!
    SystemInformationCollector.call(self)
    save!
  end

  def total_memory_gb
    return 0 unless total_memory.present?
    
    (total_memory.to_f / 1024**3).round
  end

  def uptime_days
    return 0 unless uptime_seconds.present?
    
    (uptime_seconds.to_f / 86400).to_i
  end

  def uptime_formatted
    return '0d 0h 0m' unless uptime_seconds.present?

    total_seconds = uptime_seconds.to_i
    days = total_seconds / 86400
    hours = (total_seconds % 86400) / 3600
    minutes = (total_seconds % 3600) / 60

    "#{days}d #{hours}h #{minutes}m"
  end
end
