class CreateBlobDataEntry < ActiveRecord::Migration[8.1]
  def change
    create_table :blob_data_entries, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.string :key, null: false#this is the Pk
      t.binary :data, null: false

      t.timestamps

      t.index :key, unique: true
    end
  end
end
