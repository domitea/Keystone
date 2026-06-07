class DashboardController < ApplicationController
  before_action :authenticate_user!, only: :index

  def index
    @sites_count = Site.count
    @devices_count = Device.count
    @networks_count = Network.count
    @links_count = Link.count
    @mikrotiks = Device.mikrotik.includes(:site)
    @overlaps = IpRange.overlapping_pairs
  end
end