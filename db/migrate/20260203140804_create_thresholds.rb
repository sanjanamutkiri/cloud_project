'''class CreateThresholds < ActiveRecord::Migration[8.1]
  def change
    create_table :thresholds do |t|
      t.timestamps
    end
  end
end
'''


class CreateThresholds < ActiveRecord::Migration[7.0]
  def change
    create_table :thresholds do |t|
      t.string  :metric_type, null: false
      t.decimal :warning_level, precision: 10, scale: 2, null: false
      t.decimal :critical_level, precision: 10, scale: 2, null: false
      t.timestamp :updated_at, default: -> { "CURRENT_TIMESTAMP" }
    end

    add_index :thresholds, :metric_type, unique: true

    add_check_constraint :thresholds,
      "metric_type IN ('cpu', 'memory', 'network')",
      name: "chk_metric_type"

    add_check_constraint :thresholds,
      "critical_level >= warning_level",
      name: "chk_threshold_order"
  end
end
