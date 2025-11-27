class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.integer :type, default: 0, limit: 1, null: false
      t.uuid :installation_id
      t.datetime :start_time, null: false
      t.datetime :end_time, null: false
      t.references :technician

      t.timestamps
    end
  end
end
