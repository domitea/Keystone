class DevicesController < ApplicationController
  before_action :set_device, only: %i[ show edit update destroy fetch_info live ]

  # GET /devices
  def index
    @devices = Device.includes(:site, :credential).all
  end

  # GET /devices/1
  def show
  end

  # GET /devices/1/live — SSE stream page
  def live
    unless @device.mikrotik? && @device.credential&.username.present?
      redirect_to @device, alert: "Live monitoring requires a MikroTik device with credentials."
    end
  end

  # POST /devices/1/fetch_info
  def fetch_info
    api = build_api(@device)
    identity = api.system_identity
    identity = identity.first if identity.is_a?(Array)
    resources = api.system_resource
    resources = resources.first if resources.is_a?(Array)
    interfaces = api.interfaces

    @device.update!(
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

    redirect_to @device, notice: "Device info refreshed."
  rescue MikrotikApi::Error => e
    redirect_to @device, alert: "Failed: #{e.message}"
  end

  # GET /devices/new
  def new
    @device = Device.new
  end

  # GET /devices/1/edit
  def edit
  end

  # POST /devices
  def create
    @device = Device.new(device_params)

    if @device.save
      redirect_to @device, notice: "Device was successfully created."
    else
      render :new, status: :unprocessable_content
    end
  end

  # PATCH/PUT /devices/1
  def update
    if @device.update(device_params)
      redirect_to @device, notice: "Device was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /devices/1
  def destroy
    @device.destroy!
    redirect_to devices_path, notice: "Device was successfully destroyed.", status: :see_other
  end

  # POST /devices/fetch_all
  def fetch_all
    Device.mikrotik.each do |device|
      fetch_device_info(device)
    end
    redirect_to root_path, notice: "Info refreshed for all MikroTik devices."
  end

  private

  def fetch_device_info(device)
    api = build_api(device)
    identity = api.system_identity
    identity = identity.first if identity.is_a?(Array)
    resources = api.system_resource
    resources = resources.first if resources.is_a?(Array)

    interfaces = api.interfaces

    device.update!(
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
  rescue MikrotikApi::Error
    # skip devices that fail
  end

  def set_device
    @device = Device.find(params[:id])
  end

  def build_api(device)
    cred = device.credential
    MikrotikApi.new(
      host: device.host,
      username: cred.username,
      password: cred.password,
      port: cred.port,
      use_ssl: cred.use_ssl?
    )
  end

  def parse_uptime(uptime_str)
    return unless uptime_str
    # RouterOS uptime format: "1d02:34:56" or "02:34:56"
    if uptime_str.include?("d")
      days, time = uptime_str.split("d")
      h, m, s = time.split(":").map(&:to_i)
      days.to_i.days + h.hours + m.minutes + s.seconds
    else
      h, m, s = uptime_str.split(":").map(&:to_i)
      h.hours + m.minutes + s.seconds
    end
  rescue
    0
  end

  def device_params
    params.require(:device).permit(:name, :host, :device_type, :site_id, :credential_id)
  end
end
