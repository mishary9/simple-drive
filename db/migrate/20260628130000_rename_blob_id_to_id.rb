class RenameBlobIdToId < ActiveRecord::Migration[8.1]
  def up
    # Free up the name 'id' by temporarily renaming the UUID primary key
    execute "ALTER TABLE blobs RENAME COLUMN id TO uuid"

    # Promote user-provided identifier to the column named 'id'
    execute "ALTER TABLE blobs RENAME COLUMN blob_id TO id"

    # Swap primary key: drop auto-UUID PK, make the string id the PK
    execute "ALTER TABLE blobs DROP CONSTRAINT blobs_pkey"
    execute "ALTER TABLE blobs ADD PRIMARY KEY (id)"

    # The old unique index on blob_id is now redundant — PK enforces uniqueness
    remove_index :blobs, name: "index_blobs_on_blob_id"

    # Drop the internal uuid column — no longer needed
    remove_column :blobs, :uuid
  end

  def down
    add_column :blobs, :uuid, :uuid, default: -> { "gen_random_uuid()" }, null: false
    execute "ALTER TABLE blobs DROP CONSTRAINT blobs_pkey"
    execute "ALTER TABLE blobs RENAME COLUMN id TO blob_id"
    execute "ALTER TABLE blobs RENAME COLUMN uuid TO id"
    execute "ALTER TABLE blobs ADD PRIMARY KEY (id)"
    add_index :blobs, :blob_id, unique: true
  end
end
