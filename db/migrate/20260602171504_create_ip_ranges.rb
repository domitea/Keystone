class CreateIpRanges < ActiveRecord::Migration[7.2]
  def change
    create_table :ip_ranges do |t|
      t.string :range
      t.references :network, null: false, foreign_key: true
      t.string :description

      t.timestamps
    end
  end
end
