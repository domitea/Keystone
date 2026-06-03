class Credential < ApplicationRecord
  has_many :devices, dependent: :nullify

  enum :credential_type, { api_token: 0, ssh_key: 1, password: 2 }

  validates :name, presence: true

  # ── Virtual attributes for encrypted fields ──────────────────────

  %w[password api_token ssh_key].each do |field|
    define_method(field) do
      encrypted = send(:"#{field}_encrypted")
      return nil if encrypted.blank?
      self.class.decrypt(encrypted)
    end

    define_method(:"#{field}=") do |value|
      if value.present?
        send(:"#{field}_encrypted=", self.class.encrypt(value))
      else
        send(:"#{field}_encrypted=", nil)
      end
    end
  end

  # ── Encryption helpers ───────────────────────────────────────────

  CIPHER = ActiveSupport::MessageEncryptor.new(
    Rails.application.secret_key_base[0..31]  # AES-256 needs 32 bytes
  )

  def self.encrypt(plaintext)
    CIPHER.encrypt_and_sign(plaintext)
  end

  def self.decrypt(ciphertext)
    CIPHER.decrypt_and_verify(ciphertext)
  rescue ActiveSupport::MessageEncryptor::InvalidMessage
    nil
  end
end
