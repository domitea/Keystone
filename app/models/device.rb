class Device < ApplicationRecord
  belongs_to :site
  belongs_to :credential, optional: true

  enum :device_type, { mikrotik: 0, linux_router: 1, other: 2 }

  validates :name, :host, presence: true

  # Fetch system info + interfaces from the device via REST API.
  # Returns true on success, false on failure.
  def fetch_info!
    raise "No credential configured" unless credential
    raise "Not a MikroTik device" unless mikrotik?

    api = MikrotikApi.new(
      host: host,
      username: credential.username,
      password: credential.password,
      port: credential.port,
      use_ssl: credential.use_ssl?
    )

    identity = api.system_identity
    identity = identity.first if identity.is_a?(Array)
    resources = api.system_resource
    resources = resources.first if resources.is_a?(Array)
    interfaces = api.interfaces

    update!(
      system_data: {
        identity: identity["name"],
        version: resources["version"],
        uptime: resources["uptime"],
        cpu_load: resources["cpu-load"],
        free_memory: resources["free-memory"],
        total_memory: resources["total-memory"],
        platform: resources["platform"],
        interfaces: interfaces
      },
      last_seen_at: Time.current
    )
    true
  rescue MikrotikApi::Error => e
    Rails.logger.warn "[Device] fetch_info failed for #{name}: #{e.message}"
    false
  end
end
