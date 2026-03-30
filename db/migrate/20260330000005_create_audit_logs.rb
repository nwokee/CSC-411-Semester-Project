class CreateAuditLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :audit_logs do |t|
      t.integer :doctor_id
      t.string  :action,        null: false
      t.string  :resource_type, null: false
      t.integer :resource_id
      t.jsonb   :metadata,      null: false, default: {}
      t.timestamps
    end
    add_index :audit_logs, [ :resource_type, :resource_id ]
    add_index :audit_logs, :doctor_id
    add_index :audit_logs, :action
  end
end
