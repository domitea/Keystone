class Device < ApplicationRecord
  belongs_to :site
  belongs_to :credential, optional: true

  enum :device_type, { mikrotik: 0, linux_router: 1, pfsense: 3, other: 2 }

  validates :name, :host, presence: true

  # Fetch live data from device. For mikrotik: REST API first, SSH fallback.
  # For linux/pfsense: SSH first.
  def fetch_info!
    raise "No credential configured" unless credential&.username

    case device_type
    when "mikrotik"
      fetch_via_rest || fetch_via_ssh || raise("All connection methods failed")
    when "linux_router", "pfsense"
      fetch_via_ssh || fetch_via_rest || raise("All connection methods failed")
    else
      fetch_via_ssh || raise("Unsupported device type: #{device_type}")
    end
  end

  private

  # --- REST API (MikroTik RouterOS 7) ---

  def fetch_via_rest
    return false unless credential&.username

    client = Mikrotik::Client.new(
      host: host, username: credential.username, password: credential.password || "",
      ssl: credential.use_ssl, port: credential.port
    )
    data = client.system_info
    data = data.first if data.is_a?(Array)
    identity = client.identity
    ifaces = client.interfaces
    ifaces = [ifaces] if ifaces.is_a?(Hash)

    write_info(
      device_model: data["board-name"],
      version: data["version"],
      identity: identity,
      architecture: data["architecture-name"],
      cpu_count: data["cpu-count"],
      total_memory: data["total-memory"],
      free_memory: data["free-memory"],
      uptime: data["uptime"],
      interfaces: ifaces.map { |i| normalize_interface(i) }
    )
    true
  rescue Mikrotik::ConnectionError, Mikrotik::Error, Errno::ECONNREFUSED => e
    update!(last_seen_at: Time.current)
    false
  end

  # --- SSH (Linux, FreeBSD/PFsense, fallback) ---

  def fetch_via_ssh
    return false unless credential&.username

    client = Ssh::Client.new(
      host: host, username: credential.username, password: credential.password || "",
      port: credential.port || 22
    )
    data = client.system_info
    return false if data.nil? || data.empty?

    identity = client.identity
    ifaces = client.interfaces

    write_info(
      device_model: data["board-name"],
      version: data["version"],
      identity: identity,
      architecture: data["architecture-name"] || data["platform"],
      cpu_count: data["cpu-count"],
      total_memory: data["total-memory"],
      free_memory: data["free-memory"],
      uptime: data["uptime"],
      interfaces: ifaces.map { |i| normalize_interface(i) }
    )
    true
  rescue Ssh::ConnectionError, Ssh::Error, Net::SSH::Disconnect => e
    update!(last_seen_at: Time.current)
    false
  end

  def write_info(attrs)
    update!(
      device_model: attrs[:device_model],
      version: attrs[:version],
      system_data: {
        identity: attrs[:identity],
        architecture: attrs[:architecture],
        cpu_count: attrs[:cpu_count],
        total_memory: attrs[:total_memory],
        free_memory: attrs[:free_memory],
        uptime: attrs[:uptime],
        interfaces: attrs[:interfaces]
      },
      last_seen_at: Time.current
    )
  end

  def normalize_interface(iface)
    {
      name: iface["name"],
      type: iface["type"],
      mac_address: iface["mac_address"] || iface["mac-address"],
      running: iface["running"],
      disabled: iface["disabled"]
    }
  end
end
