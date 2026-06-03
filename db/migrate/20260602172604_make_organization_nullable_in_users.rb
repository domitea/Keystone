class MakeOrganizationNullableInUsers < ActiveRecord::Migration[7.2]
  def change
    change_column_null :users, :organization_id, true
  end
end
