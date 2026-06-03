class Network < ApplicationRecord
  belongs_to :site
  has_many :ip_ranges, dependent: :destroy

  validates :name, presence: true
end
