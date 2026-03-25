class CreateLabOrderTests < ActiveRecord::Migration[8.1]
  def change
    create_table :lab_order_tests do |t|
      t.references :lab_order, null: false, foreign_key: true
      t.references :lab_test,  null: false, foreign_key: true
      t.timestamps
    end
    add_index :lab_order_tests, [ :lab_order_id, :lab_test_id ], unique: true
  end
end
