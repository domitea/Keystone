# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_06_03_115658) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "credentials", force: :cascade do |t|
    t.string "name"
    t.string "username"
    t.string "password_encrypted"
    t.string "api_token_encrypted"
    t.text "ssh_key_encrypted"
    t.integer "credential_type"
    t.integer "port"
    t.boolean "use_ssl"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "devices", force: :cascade do |t|
    t.string "name"
    t.string "host"
    t.integer "device_type"
    t.bigint "site_id", null: false
    t.bigint "credential_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "system_data"
    t.datetime "last_seen_at"
    t.index ["credential_id"], name: "index_devices_on_credential_id"
    t.index ["site_id"], name: "index_devices_on_site_id"
  end

  create_table "ip_ranges", force: :cascade do |t|
    t.string "range"
    t.bigint "network_id", null: false
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["network_id"], name: "index_ip_ranges_on_network_id"
  end

  create_table "links", force: :cascade do |t|
    t.string "name"
    t.bigint "site_a_id", null: false
    t.bigint "site_b_id", null: false
    t.integer "link_type"
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["site_a_id"], name: "index_links_on_site_a_id"
    t.index ["site_b_id"], name: "index_links_on_site_b_id"
  end

  create_table "networks", force: :cascade do |t|
    t.string "name"
    t.integer "vlan_id"
    t.bigint "site_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["site_id"], name: "index_networks_on_site_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "sites", force: :cascade do |t|
    t.string "name"
    t.bigint "organization_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id"], name: "index_sites_on_organization_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "organization_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["organization_id"], name: "index_users_on_organization_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "devices", "credentials"
  add_foreign_key "devices", "sites"
  add_foreign_key "ip_ranges", "networks"
  add_foreign_key "links", "sites", column: "site_a_id"
  add_foreign_key "links", "sites", column: "site_b_id"
  add_foreign_key "networks", "sites"
  add_foreign_key "sites", "organizations"
  add_foreign_key "users", "organizations"
end
