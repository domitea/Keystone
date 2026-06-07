class Site < ApplicationRecord
  belongs_to :organization
  has_many :devices, dependent: :destroy
  has_many :networks, dependent: :destroy
  has_many :links_as_a, class_name: "Link", foreign_key: :site_a_id, dependent: :destroy
  has_many :links_as_b, class_name: "Link", foreign_key: :site_b_id, dependent: :destroy
end
