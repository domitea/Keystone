json.extract! device, :id, :name, :host, :device_type, :site_id, :credential_id, :created_at, :updated_at
json.url device_url(device, format: :json)
