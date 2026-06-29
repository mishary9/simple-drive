class CreateBlobs < ActiveRecord::Migration[8.1]
  def change
    create_table :blobs, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string  :blob_id,         null: false
      t.string  :storage_backend, null: false
      t.bigint  :byte_size,            null: false, default: 0
      t.timestamps

      t.index :blob_id, unique: true
    end
  end
end
