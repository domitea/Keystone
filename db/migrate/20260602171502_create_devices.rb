class CreateDevices < ActiveRecord::Migration[7.2]
  def change
    create_table :devices do |t|
      t.string :name
      t.string :host
      t.integer :device_type
      t.references :site, null: false, foreign_key: true
      t.references :credential, null: false, foreign_key: true

      t.timestamps
    end
  end
end
