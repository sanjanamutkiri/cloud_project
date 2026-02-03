'''class CreateAlerts < ActiveRecord::Migration[8.1]
  def change
    create_table :alerts do |t|
      t.timestamps
    end
  end
end
'''

class CreateAlerts < ActiveRecord::Migration[7.0]
  def change
    create_table :alerts do |t|
      t.string  :alert_type, null: false
      t.string  :severity, null: false
      t.text    :message, null: false
      t.decimal :metric_value, precision: 10, scale: 2, null: false
      t.decimal :threshold_value, precision: 10, scale: 2, null: false
      t.boolean :is_resolved, default: false
      t.timestamp :resolved_at
      t.timestamp :created_at, default: -> { "CURRENT_TIMESTAMP" }
    end

    add_index :alerts, :created_at, order: { created_at: :desc }
    add_index :alerts, :severity
    add_index :alerts, :alert_type
    add_index :alerts, :is_resolved
    add_index :alerts, :is_resolved,
      where: "is_resolved = false",
      name: "idx_alerts_unresolved"

    add_check_constraint :alerts,
      "severity IN ('warning', 'critical')",
      name: "chk_severity"

    add_check_constraint :alerts,
      "alert_type IN (
        'CPU_WARNING','CPU_CRITICAL',
        'MEMORY_WARNING','MEMORY_CRITICAL',
        'NETWORK_WARNING','NETWORK_CRITICAL'
      )",
      name: "chk_alert_types"

    add_check_constraint :alerts,
      "(is_resolved = false AND resolved_at IS NULL)
       OR
       (is_resolved = true AND resolved_at IS NOT NULL)",
      name: "chk_resolved_at"
  end
end
