class CreateLabTests < ActiveRecord::Migration[8.1]
  def change
    create_table :lab_tests do |t|
      t.references :laboratory, null: false, foreign_key: true
      t.string :name, null: false
      t.string :loinc_code                  # LOINC standard code
      t.string :cpt_code                    # CPT billing code
      t.text   :description
      t.decimal :price, precision: 8, scale: 2

      t.timestamps
    end
  end
end
