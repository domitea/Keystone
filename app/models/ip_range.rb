require "ipaddr"

class IpRange < ApplicationRecord
  belongs_to :network

  validates :range, presence: true
  validate :valid_cidr

  def network_addr
    @network_addr ||= IPAddr.new(range)
  rescue IPAddr::InvalidAddressError
    nil
  end

  def overlaps?(other)
    a = network_addr
    b = other.network_addr
    return false unless a && b
    a.include?(b) || b.include?(a)
  end

  def overlapping_others
    IpRange.where.not(id: id).select { |r| overlaps?(r) }
  end

  def self.overlapping_pairs
    pairs = []
    all_ranges = all.to_a
    all_ranges.combination(2).each { |a, b| pairs << [a, b] if a.overlaps?(b) }
    pairs
  end

  private

  def valid_cidr
    IPAddr.new(range)
  rescue IPAddr::InvalidAddressError
    errors.add(:range, "is not a valid CIDR (e.g. 10.0.1.0/24)")
  end
end
