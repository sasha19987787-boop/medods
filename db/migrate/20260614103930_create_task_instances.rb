class CreateTaskInstances < ActiveRecord::Migration[7.2]
  def change
    create_table :task_instances do |t|
      t.references :task_template, null: false, foreign_key: true
      t.date :date, null: false
      t.integer :status, null: false, default: 0
      t.time :custom_time

      t.timestamps
    end

    add_index :task_instances, [ :task_template_id, :date ], unique: true
  end
end
