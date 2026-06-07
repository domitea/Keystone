class Organization < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :sites, dependent: :destroy
end
