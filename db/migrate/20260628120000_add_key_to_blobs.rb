class AddKeyToBlobs < ActiveRecord::Migration[8.1]
  def change
    add_column :blobs, :key, :string, null: false, default: ""
    add_index  :blobs, :key, unique: true
    change_column_default :blobs, :key, from: "", to: nil
  end
end
