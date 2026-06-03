class SimplifyCredentials < ActiveRecord::Migration[7.2]
  def change
    rename_column :credentials, :password_encrypted, :password
    rename_column :credentials, :api_token_encrypted, :api_token
    rename_column :credentials, :ssh_key_encrypted, :ssh_key
  end
end
