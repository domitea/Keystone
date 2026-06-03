class DevicesController < ApplicationController
  before_action :set_device, only: %i[ show edit update destroy fetch_info ]

  # GET /devices or /devices.json
  def index
    @devices = Device.all
  end

  # POST /devices/fetch_all
  def fetch_all
    devices = Device.mikrotik
    results = { success: 0, failed: 0, errors: [] }

    devices.each do |device|
      begin
        device.fetch_info!
        results[:success] += 1
      rescue => e
        results[:failed] += 1
        results[:errors] << "#{device.name}: #{e.message}"
      end
    end

    notice = "Refreshed #{results[:success]} devices"
    notice += " (#{results[:failed]} failed)" if results[:failed] > 0
    alert = results[:errors].join(", ") if results[:errors].any?

    redirect_to devices_path, notice: notice, alert: alert
  end

  # POST /devices/1/fetch_info
  def fetch_info
    @device.fetch_info!
    redirect_to @device, notice: "Device info refreshed successfully."
  rescue Mikrotik::Error => e
    redirect_to @device, alert: "Failed to fetch: #{e.message}"
  end

  # GET /devices/1 or /devices/1.json
  def show
  end

  # GET /devices/new
  def new
    @device = Device.new
  end

  # GET /devices/1/edit
  def edit
  end

  # POST /devices or /devices.json
  def create
    @device = Device.new(device_params)

    respond_to do |format|
      if @device.save
        format.html { redirect_to @device, notice: "Device was successfully created." }
        format.json { render :show, status: :created, location: @device }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @device.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /devices/1 or /devices/1.json
  def update
    respond_to do |format|
      if @device.update(device_params)
        format.html { redirect_to @device, notice: "Device was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @device }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @device.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /devices/1 or /devices/1.json
  def destroy
    @device.destroy!

    respond_to do |format|
      format.html { redirect_to devices_path, notice: "Device was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_device
      @device = Device.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def device_params
      params.require(:device).permit(:name, :host, :device_type, :site_id, :credential_id)
    end
end
