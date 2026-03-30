class AddFieldsToLabResults < ActiveRecord::Migration[8.1]
  def change
    add_column :lab_results, :accession_number, :string
    add_column :lab_results, :abnormal_flag, :boolean, null: false, default: false
    add_column :lab_results, :acknowledged_at, :datetime
    add_column :lab_results, :acknowledged_by_id, :integer
    add_index  :lab_results, :accession_number, unique: true, where: "accession_number IS NOT NULL"
  end
end
