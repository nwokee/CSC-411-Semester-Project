class AddTransmissionFieldsToLabOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :lab_orders, :transmission_attempts, :integer, null: false, default: 0
    add_column :lab_orders, :last_error, :text
  end
end
