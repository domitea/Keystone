class AddPortToCredentials < ActiveRecord::Migration[7.2]
  def change
    add_column :credentials, :port, :integer
  end
end
