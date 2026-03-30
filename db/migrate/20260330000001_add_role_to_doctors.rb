class AddRoleToDoctors < ActiveRecord::Migration[8.1]
  def change
    add_column :doctors, :role, :string, null: false, default: "doctor"
    add_index  :doctors, :role
  end
end
