class Site < ApplicationRecord
  belongs_to :organization
  has_many :devices, dependent: :destroy
  has_many :networks, dependent: :destroy
  has_many :site_a_links, class_name: "Link", foreign_key: :site_a_id, dependent: :destroy
  has_many :site_b_links, class_name: "Link", foreign_key: :site_b_id, dependent: :destroy

  validates :name, presence: true

  def links
    Link.where("site_a_id = ? OR site_b_id = ?", id, id)
  end
end
