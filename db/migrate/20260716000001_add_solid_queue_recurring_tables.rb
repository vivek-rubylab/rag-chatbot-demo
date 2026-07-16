class AddSolidQueueRecurringTables < ActiveRecord::Migration[8.0]
  def change
    create_table :solid_queue_recurring_tasks, if_not_exists: true do |t|
      t.string :key, null: false
      t.string :schedule, null: false
      t.string :command, limit: 2048
      t.string :class_name
      t.text :arguments
      t.string :queue_name
      t.integer :priority, default: 0
      t.boolean :static, default: true, null: false
      t.text :description
      t.timestamps null: false

      t.index :key, unique: true, name: "index_solid_queue_recurring_tasks_on_key"
      t.index :static, name: "index_solid_queue_recurring_tasks_on_static"
    end

    create_table :solid_queue_recurring_executions, if_not_exists: true do |t|
      t.references :job, null: false, index: { unique: true }
      t.string :task_key, null: false
      t.datetime :run_at, null: false
      t.datetime :created_at, null: false

      t.index %i[task_key run_at],
              unique: true,
              name: "index_solid_queue_recurring_executions_on_task_key_and_run_at"
    end

    add_foreign_key :solid_queue_recurring_executions,
                    :solid_queue_jobs,
                    column: :job_id,
                    on_delete: :cascade,
                    if_not_exists: true
  end
end
