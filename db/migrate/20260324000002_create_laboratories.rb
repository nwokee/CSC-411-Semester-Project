class CreateLaboratories < ActiveRecord::Migration[8.1]
  def change
    create_table :laboratories do |t|
      t.string  :name, null: false
      t.string  :adapter_type, null: false, default: "rest"   # "rest" | "file"
      t.string  :endpoint_url
      t.string  :order_format, null: false, default: "json"   # "json" | "hl7"
      t.string  :result_format, null: false, default: "json"
      t.text    :api_key_encrypted
      t.boolean :active, default: true

      t.timestamps
    end
  end
end
