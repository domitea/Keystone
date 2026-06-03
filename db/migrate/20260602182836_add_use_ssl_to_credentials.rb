class AddUseSslToCredentials < ActiveRecord::Migration[7.2]
  def change
    add_column :credentials, :use_ssl, :boolean
  end
end
