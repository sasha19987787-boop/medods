class CreateTaskTemplates < ActiveRecord::Migration[7.2]
  def change
    create_table :task_templates do |t|
      t.string :title, null: false
      t.text :description
      t.integer :recurrence_type, null: false, default: 0
      t.jsonb :recurrence_params, default: {}, null: false
      t.date :start_date, null: false
      t.date :end_date

      t.timestamps
    end
  end
end
