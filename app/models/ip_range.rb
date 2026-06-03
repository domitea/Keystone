class IpRange < ApplicationRecord
  belongs_to :network
  belongs_to :device, optional: true

  validates :range, presence: true
end
