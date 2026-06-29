class MakeKeyPrimaryKeyInBlobDataEntries < ActiveRecord::Migration[8.1]
  def up
    execute "ALTER TABLE blob_data_entries DROP CONSTRAINT blob_data_entries_pkey"
    execute "ALTER TABLE blob_data_entries ADD PRIMARY KEY (key)"
    remove_index :blob_data_entries, name: "index_blob_data_entries_on_key"
    remove_column :blob_data_entries, :id
  end

  def down
    add_column :blob_data_entries, :id, :uuid, default: -> { "gen_random_uuid()" }, null: false
    execute "ALTER TABLE blob_data_entries DROP CONSTRAINT blob_data_entries_pkey"
    execute "ALTER TABLE blob_data_entries ADD PRIMARY KEY (id)"
    add_index :blob_data_entries, :key, unique: true
  end
end
