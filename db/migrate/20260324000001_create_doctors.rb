class CreateDoctors < ActiveRecord::Migration[8.1]
  def change
    create_table :doctors do |t|
      t.string :name, null: false
      t.string :npi, null: false                   # National Provider Identifier
      t.string :email, null: false
      t.string :specialty
      t.string :password_digest, null: false

      t.timestamps
    end
    add_index :doctors, :npi, unique: true
    add_index :doctors, :email, unique: true
  end
end
