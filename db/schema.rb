# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_02_03_140849) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "alerts", force: :cascade do |t|
    t.string "alert_type", null: false
    t.datetime "created_at", precision: nil, default: -> { "CURRENT_TIMESTAMP" }
    t.boolean "is_resolved", default: false
    t.text "message", null: false
    t.decimal "metric_value", precision: 10, scale: 2, null: false
    t.datetime "resolved_at", precision: nil
    t.string "severity", null: false
    t.decimal "threshold_value", precision: 10, scale: 2, null: false
    t.index ["alert_type"], name: "index_alerts_on_alert_type"
    t.index ["created_at"], name: "index_alerts_on_created_at", order: :desc
    t.index ["is_resolved"], name: "idx_alerts_unresolved", where: "(is_resolved = false)"
    t.index ["is_resolved"], name: "index_alerts_on_is_resolved"
    t.index ["severity"], name: "index_alerts_on_severity"
    t.check_constraint "alert_type::text = ANY (ARRAY['CPU_WARNING'::character varying, 'CPU_CRITICAL'::character varying, 'MEMORY_WARNING'::character varying, 'MEMORY_CRITICAL'::character varying, 'NETWORK_WARNING'::character varying, 'NETWORK_CRITICAL'::character varying]::text[])", name: "chk_alert_types"
    t.check_constraint "is_resolved = false AND resolved_at IS NULL OR is_resolved = true AND resolved_at IS NOT NULL", name: "chk_resolved_at"
    t.check_constraint "severity::text = ANY (ARRAY['warning'::character varying, 'critical'::character varying]::text[])", name: "chk_severity"
  end

  create_table "cpu_allocations", force: :cascade do |t|
    t.integer "allocated_cores", null: false
    t.string "reason", limit: 500
    t.integer "total_cores", null: false
    t.datetime "updated_at", precision: nil, default: -> { "CURRENT_TIMESTAMP" }
    t.index ["updated_at"], name: "index_cpu_allocations_on_updated_at"
    t.check_constraint "allocated_cores <= total_cores", name: "chk_allocated_not_exceed_total"
    t.check_constraint "allocated_cores > 0", name: "chk_allocated_cores_positive"
    t.check_constraint "total_cores > 0", name: "chk_total_cores_positive"
  end

  create_table "system_informations", force: :cascade do |t|
    t.string "architecture", null: false
    t.string "cpu_model", null: false
    t.datetime "created_at", null: false
    t.string "hostname", null: false
    t.integer "total_cores", null: false
    t.bigint "total_memory", null: false
    t.datetime "updated_at", null: false
    t.bigint "uptime_seconds"
    t.check_constraint "total_cores > 0", name: "chk_total_cores_positive"
    t.check_constraint "total_memory > 0", name: "chk_total_memory_positive"
    t.check_constraint "uptime_seconds >= 0", name: "chk_uptime_non_negative"
  end

  create_table "system_metrics", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.decimal "cpu_usage", precision: 5, scale: 2, null: false
    t.datetime "created_at", precision: nil, default: -> { "CURRENT_TIMESTAMP" }
    t.decimal "memory_usage", precision: 5, scale: 2, null: false
    t.decimal "network_in_bytes", precision: 12, scale: 2, null: false
    t.decimal "network_out_bytes", precision: 12, scale: 2, null: false
    t.index ["cpu_usage"], name: "index_system_metrics_on_cpu_usage"
    t.index ["created_at"], name: "index_system_metrics_on_created_at"
    t.index ["memory_usage"], name: "index_system_metrics_on_memory_usage"
    t.check_constraint "cpu_usage >= 0::numeric AND cpu_usage <= 100::numeric", name: "chk_cpu_usage_range"
    t.check_constraint "memory_usage >= 0::numeric AND memory_usage <= 100::numeric", name: "chk_memory_usage_range"
    t.check_constraint "network_in_bytes >= 0::numeric", name: "chk_network_in_non_negative"
    t.check_constraint "network_out_bytes >= 0::numeric", name: "chk_network_out_non_negative"
  end

  create_table "thresholds", force: :cascade do |t|
    t.decimal "critical_level", precision: 10, scale: 2, null: false
    t.string "metric_type", null: false
    t.datetime "updated_at", precision: nil, default: -> { "CURRENT_TIMESTAMP" }
    t.decimal "warning_level", precision: 10, scale: 2, null: false
    t.index ["metric_type"], name: "index_thresholds_on_metric_type", unique: true
    t.check_constraint "critical_level >= warning_level", name: "chk_threshold_order"
    t.check_constraint "metric_type::text = ANY (ARRAY['cpu'::character varying, 'memory'::character varying, 'network'::character varying]::text[])", name: "chk_metric_type"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.string "username", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end
end
