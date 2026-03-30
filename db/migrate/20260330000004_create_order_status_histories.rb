class CreateOrderStatusHistories < ActiveRecord::Migration[8.1]
  def change
    create_table :order_status_histories do |t|
      t.references :lab_order, null: false, foreign_key: true
      t.string  :from_status
      t.string  :to_status, null: false
      t.integer :changed_by_id
      t.timestamps
    end
  end
end
