'''class CreateSystemInformations < ActiveRecord::Migration[8.1]
  def change
    create_table :system_informations do |t|
      t.timestamps
    end
  end
end
'''

class CreateSystemInformations < ActiveRecord::Migration[7.0]
  def change
    create_table :system_informations do |t|
      t.string  :hostname, null: false
      t.string  :architecture, null: false
      t.string  :cpu_model, null: false
      t.bigint  :total_memory, null: false
      t.integer :total_cores, null: false
      t.bigint  :uptime_seconds

      t.timestamps
    end

    add_check_constraint :system_informations,
      "total_memory > 0",
      name: "chk_total_memory_positive"

    add_check_constraint :system_informations,
      "total_cores > 0",
      name: "chk_total_cores_positive"

    add_check_constraint :system_informations,
      "uptime_seconds >= 0",
      name: "chk_uptime_non_negative"
  end
end
