# frozen_string_literal: true

class Threshold < ApplicationRecord
  # Metric types
  METRIC_TYPES = %w[cpu memory network].freeze

  # Validations
  validates :metric_type, presence: true,
                          uniqueness: true,
                          inclusion: { in: METRIC_TYPES }

  validates :warning_level, presence: true,
                            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  validates :critical_level, presence: true,
                             numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  validate :critical_must_be_greater_than_warning

  # Scopes
  scope :for_metric, ->(metric_type) { where(metric_type: metric_type).take }
  scope :all_thresholds, -> { order(:metric_type) }

  private

  # Validate that critical level is greater than or equal to warning level
  def critical_must_be_greater_than_warning
    return unless warning_level.present? && critical_level.present?

    if critical_level < warning_level
      errors.add(:critical_level, 'must be greater than or equal to warning level')
    end
  end
end
