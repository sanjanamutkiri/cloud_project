# frozen_string_literal: true

class Alert < ApplicationRecord
  # Constants for enums/validations
  SEVERITIES = %w[warning critical].freeze
  ALERT_TYPES = %w[
    CPU_WARNING CPU_CRITICAL
    MEMORY_WARNING MEMORY_CRITICAL
    NETWORK_WARNING NETWORK_CRITICAL
  ].freeze

  # Validations
  validates :alert_type, presence: true, inclusion: { in: ALERT_TYPES }
  validates :severity, presence: true, inclusion: { in: SEVERITIES }
  validates :message, presence: true
  validates :metric_value, presence: true, numericality: true
  validates :threshold_value, presence: true, numericality: true
  
  # Ensure resolution consistency (db constraints handle this too, but good to have in app)
  validates :resolved_at, presence: true, if: :is_resolved
  validates :resolved_at, absence: true, unless: :is_resolved

  # Scopes
  scope :unresolved, -> { where(is_resolved: false) }
  scope :resolved, -> { where(is_resolved: true) }
  scope :recent, -> { order(created_at: :desc) }
  
  # Actions
  def resolve!
    return if is_resolved?

    update!(
      is_resolved: true,
      resolved_at: Time.current
    )
  end
end
