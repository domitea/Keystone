class Device < ApplicationRecord
  belongs_to :site
  belongs_to :credential, optional: true

  enum :device_type, { mikrotik: 0, linux: 1 }

  scope :mikrotik, -> { where(device_type: :mikrotik) }

  def mikrotik?
    device_type == "mikrotik"
  end

  def linux?
    device_type == "linux"
  end

  def fetch_info!
    return unless mikrotik? && credential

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
  end
end
