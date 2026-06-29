class Blob < ApplicationRecord
  before_validation :assign_key, on: :create

  validates :id,              presence: true, length: { maximum: 1024 }
  validates :storage_backend, presence: true
  validates :byte_size,       presence: true, numericality: { greater_than: 0,
    only_integer: true }
  validates :key,             presence: true, uniqueness: true, length: { maximum: 1024 }

  def assign_key
    self.key ||= SecureRandom.base36(28)
  end
end
