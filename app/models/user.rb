class User < ApplicationRecord
  has_secure_password

  validates :username, presence: true, uniqueness: true
  validates :password, presence: true, length: { minimum: 8 }

  def as_json(options = {})
    super(options.merge(only: [ :id, :username ]))
  end
end
