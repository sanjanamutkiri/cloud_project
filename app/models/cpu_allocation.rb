# frozen_string_literal: true

class CpuAllocation < ApplicationRecord
  # Constant single record ID
  SINGLETON_ID = 1

  # Validations
  validates :total_cores, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :allocated_cores, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validate :allocated_does_not_exceed_total

  # Class methods
  class << self
    # Get current CPU allocation (singleton pattern)
    # @return [CpuAllocation] Current allocation record
    def current
      # Ensure there is always a record
      find_or_create_by(id: SINGLETON_ID) do |allocation|
        allocation.total_cores = Sys::CPU.processors.count rescue 8
        allocation.allocated_cores = 1 # Start safe
        allocation.reason = 'Initial allocation'
      end
    end
  end

  private

  def allocated_does_not_exceed_total
    return unless allocated_cores.present? && total_cores.present?

    if allocated_cores > total_cores
      errors.add(:allocated_cores, "cannot exceed total cores (#{total_cores})")
    end
  end
end
