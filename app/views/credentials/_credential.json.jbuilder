json.extract! credential, :id, :name, :username, :password, :api_token, :ssh_key, :credential_type, :use_ssl, :created_at, :updated_at
json.url credential_url(credential, format: :json)
