class User < ApplicationRecord
  belongs_to :organization, optional: true

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  def can_manage?(record)
    record.organization_id == organization_id
  end
end
