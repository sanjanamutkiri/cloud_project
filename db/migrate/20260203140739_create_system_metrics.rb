'''class CreateSystemMetrics < ActiveRecord::Migration[8.1]
  def change
    create_table :system_metrics do |t|
      t.timestamps
    end
  end
end
'''

class CreateSystemMetrics < ActiveRecord::Migration[7.0]
  def change
    create_table :system_metrics, id: :uuid do |t|
      t.decimal :cpu_usage, precision: 5, scale: 2, null: false
      t.decimal :memory_usage, precision: 5, scale: 2, null: false
      t.decimal :network_in_bytes, precision: 12, scale: 2, null: false
      t.decimal :network_out_bytes, precision: 12, scale: 2, null: false
      t.timestamp :created_at, default: -> { "CURRENT_TIMESTAMP" }
    end

    add_index :system_metrics, :cpu_usage
    add_index :system_metrics, :memory_usage
    add_index :system_metrics, :created_at

    add_check_constraint :system_metrics,
      "cpu_usage BETWEEN 0 AND 100",
      name: "chk_cpu_usage_range"

    add_check_constraint :system_metrics,
      "memory_usage BETWEEN 0 AND 100",
      name: "chk_memory_usage_range"

    add_check_constraint :system_metrics,
      "network_in_bytes >= 0",
      name: "chk_network_in_non_negative"

    add_check_constraint :system_metrics,
      "network_out_bytes >= 0",
      name: "chk_network_out_non_negative"
  end
end
