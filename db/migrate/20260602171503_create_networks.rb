class CreateNetworks < ActiveRecord::Migration[7.2]
  def change
    create_table :networks do |t|
      t.string :name
      t.integer :vlan_id
      t.references :site, null: false, foreign_key: true

      t.timestamps
    end
  end
end
