class BlobDataEntry < ApplicationRecord
  # default is id
  self.primary_key = "key"

  validates :key, presence: true
  validates :data, presence: true
end
