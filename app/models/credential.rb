class Credential < ApplicationRecord
  has_many :devices, dependent: :nullify

  enum :credential_type, { api_token: 0, ssh_key: 1, password: 2 }

  validates :name, presence: true
end
