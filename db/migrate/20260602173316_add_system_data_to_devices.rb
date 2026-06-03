class AddSystemDataToDevices < ActiveRecord::Migration[7.2]
  def change
    add_column :devices, :system_data, :json
    add_column :devices, :last_seen_at, :datetime
    add_column :devices, :device_model, :string
    add_column :devices, :version, :string
  end
end
