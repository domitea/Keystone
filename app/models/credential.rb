class Credential < ApplicationRecord
  has_many :devices, dependent: :nullify

  enum :credential_type, { password: 0, api_token: 1, ssh_key: 2 }

  encrypts :password
  encrypts :api_token
  encrypts :ssh_key

  validates :name, presence: true
  validates :username, presence: true, if: -> { password? || ssh_key? }
  validates :password, presence: true, if: -> { password? }

  def use_ssl?
    return true if use_ssl.nil?
    use_ssl
  end
end
