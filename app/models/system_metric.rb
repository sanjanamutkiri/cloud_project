# frozen_string_literal: true

class SystemMetric < ApplicationRecord
  # Validations
  validates :cpu_usage, presence: true,
                        numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  validates :memory_usage, presence: true,
                           numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  validates :network_in_bytes, presence: true,
                               numericality: { greater_than_or_equal_to: 0 }

  validates :network_out_bytes, presence: true,
                                numericality: { greater_than_or_equal_to: 0 }

  # Scopes
  scope :recent, ->(limit = 10) { order(created_at: :desc).limit(limit) }
  scope :between_dates, ->(start_date, end_date) { where(created_at: start_date..end_date) }

  # Class methods
  class << self
    # Get the most recent metric
    # @return [SystemMetric, nil] Latest metric or nil
    def current
      order(created_at: :desc).first
    end
  end
end
