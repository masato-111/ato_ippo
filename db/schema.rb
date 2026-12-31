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

ActiveRecord::Schema[8.1].define(version: 2026_12_26_060000) do
  create_table "entries", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "opportunity_id", null: false
    t.integer "help_request_id"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["help_request_id"], name: "index_entries_on_help_request_id"
    t.index ["opportunity_id"], name: "index_entries_on_opportunity_id"
    t.index ["user_id", "opportunity_id"], name: "index_entries_on_user_id_and_opportunity_id", unique: true
    t.index ["user_id"], name: "index_entries_on_user_id"
  end

  create_table "help_requests", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "title", null: false
    t.text "body"
    t.string "category", null: false
    t.json "barriers", default: [], null: false
    t.integer "review_status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_help_requests_on_user_id"
  end

  create_table "opportunities", force: :cascade do |t|
    t.integer "provider_id", null: false
    t.string "title", null: false
    t.text "description", null: false
    t.string "category", null: false
    t.string "requirements", null: false
    t.integer "cost", default: 0, null: false
    t.boolean "online", default: false, null: false
    t.string "location"
    t.boolean "transport_support", default: false, null: false
    t.boolean "beginner_ok", default: false, null: false
    t.integer "duration_minutes"
    t.datetime "starts_at"
    t.text "join_info"
    t.integer "review_status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "external_url"
    t.string "organizer"
    t.datetime "apply_by"
    t.date "checked_on"
    t.index ["external_url"], name: "index_opportunities_on_external_url"
    t.index ["provider_id"], name: "index_opportunities_on_provider_id"
  end

  create_table "proposals", force: :cascade do |t|
    t.integer "help_request_id", null: false
    t.integer "provider_id", null: false
    t.string "title", null: false
    t.text "description", null: false
    t.integer "cost", default: 0, null: false
    t.boolean "online", default: true, null: false
    t.integer "duration_minutes", null: false
    t.string "schedule", null: false
    t.text "join_info", null: false
    t.integer "status", default: 0, null: false
    t.integer "review_status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["help_request_id"], name: "index_proposals_on_help_request_id"
    t.index ["provider_id"], name: "index_proposals_on_provider_id"
  end

  create_table "reports", force: :cascade do |t|
    t.integer "reporter_id", null: false
    t.string "reportable_type", null: false
    t.integer "reportable_id", null: false
    t.text "reason", null: false
    t.datetime "resolved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reportable_type", "reportable_id"], name: "index_reports_on_reportable"
    t.index ["reporter_id"], name: "index_reports_on_reporter_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "nickname", default: "", null: false
    t.integer "role", default: 0, null: false
    t.string "organization_name"
    t.datetime "verified_at"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "entries", "help_requests"
  add_foreign_key "entries", "opportunities"
  add_foreign_key "entries", "users"
  add_foreign_key "help_requests", "users"
  add_foreign_key "opportunities", "users", column: "provider_id"
  add_foreign_key "proposals", "help_requests"
  add_foreign_key "proposals", "users", column: "provider_id"
  add_foreign_key "reports", "users", column: "reporter_id"
  add_foreign_key "sessions", "users"
end
