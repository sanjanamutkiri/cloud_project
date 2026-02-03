'''class CreateCpuAllocations < ActiveRecord::Migration[8.1]
  def change
    create_table :cpu_allocations do |t|
      t.timestamps
    end
  end
end
'''


class CreateCpuAllocations < ActiveRecord::Migration[7.0]
  def change
    create_table :cpu_allocations do |t|
      t.integer :total_cores, null: false
      t.integer :allocated_cores, null: false
      t.string  :reason, limit: 500
      t.timestamp :updated_at, default: -> { "CURRENT_TIMESTAMP" }
    end

    add_index :cpu_allocations, :updated_at

    add_check_constraint :cpu_allocations,
      "total_cores > 0",
      name: "chk_total_cores_positive"

    add_check_constraint :cpu_allocations,
      "allocated_cores > 0",
      name: "chk_allocated_cores_positive"

    add_check_constraint :cpu_allocations,
      "allocated_cores <= total_cores",
      name: "chk_allocated_not_exceed_total"
  end
end
