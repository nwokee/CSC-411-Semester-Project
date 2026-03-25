class CreateLabOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :lab_orders do |t|
      t.references :doctor,      null: false, foreign_key: true
      t.references :laboratory,  null: false, foreign_key: true

      # Patient info (in real system this would be a Patient model / FHIR resource)
      t.string  :patient_name,    null: false
      t.date    :patient_dob,     null: false
      t.string  :patient_id                   # MRN or patient identifier
      t.string  :patient_insurance_id

      t.string  :status, null: false, default: "draft"
      # Statuses: draft | submitted | acknowledged | in_progress | resulted | error

      t.string  :external_order_id            # ID returned by the lab
      t.text    :clinical_notes
      t.string  :priority, default: "routine" # routine | urgent | stat
      t.datetime :submitted_at
      t.datetime :resulted_at

      t.timestamps
    end
    add_index :lab_orders, :status
    add_index :lab_orders, :external_order_id
  end
end
