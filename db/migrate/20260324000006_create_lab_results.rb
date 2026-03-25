class CreateLabResults < ActiveRecord::Migration[8.1]
  def change
    create_table :lab_results do |t|
      t.references :lab_order, null: false, foreign_key: true
      t.jsonb  :result_data, null: false, default: {}
      t.string :status, null: false, default: "preliminary"
      # Statuses: preliminary | final | corrected | cancelled
      t.string :raw_format                  # "json" | "hl7" — what we received
      t.text   :raw_payload                 # original payload from lab
      t.datetime :received_at
      t.datetime :verified_at

      t.timestamps
    end
    add_index :lab_results, :lab_order_id
    add_index :lab_results, :result_data, using: :gin
  end
end
