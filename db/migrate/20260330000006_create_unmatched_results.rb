class CreateUnmatchedResults < ActiveRecord::Migration[8.1]
  def change
    create_table :unmatched_results do |t|
      t.text    :raw_payload
      t.string  :raw_format
      t.string  :reason,      null: false
      t.jsonb   :parsed_data, null: false, default: {}
      t.datetime :received_at
      t.boolean :reviewed,    null: false, default: false
      t.timestamps
    end
  end
end
