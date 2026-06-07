class IpRange < ApplicationRecord
  belongs_to :network
  validates :range, presence: true

  # CIDR → [first_ip_integer, last_ip_integer]
  def self.cidr_to_range(cidr)
    ip_str, prefix = cidr.split("/")
    prefix = prefix.to_i
    ip_int = IPAddr.new(ip_str, Socket::AF_INET).to_i
    mask = (2**32 - 1) ^ (2**(32 - prefix) - 1)
    network = ip_int & mask
    broadcast = network | (2**(32 - prefix) - 1)
    [network, broadcast]
  rescue IPAddr::InvalidAddressError
    nil
  end

  # Find all overlapping pairs across different sites
  def self.overlapping_pairs
    ranges = all.to_a
    pairs = []

    ranges.each_with_index do |a, i|
      a_range = cidr_to_range(a.range)
      next unless a_range

      ranges[(i + 1)..].each do |b|
        next if a.network&.site_id == b.network&.site_id

        b_range = cidr_to_range(b.range)
        next unless b_range

        # Check overlap: one range starts before the other ends
        if a_range[0] <= b_range[1] && b_range[0] <= a_range[1]
          pairs << [a, b]
        end
      end
    end

    pairs
  end
end
