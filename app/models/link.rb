class Link < ApplicationRecord
  belongs_to :site_a, class_name: "Site"
  belongs_to :site_b, class_name: "Site"

  enum :link_type, { wireguard: 0, ipsec: 1, openvpn: 2, gre: 3, other: 4 }

  validates :name, presence: true
end
