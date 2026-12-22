class CreateAtoIppoTables < ActiveRecord::Migration[8.1]
def change
  change_table :users do |t|
    t.string   :nickname, null: false, default: ""
    t.integer  :role, null: false, default: 0
    t.string   :organization_name
    t.datetime :verified_at
  end

  create_table :opportunities do |t|
    t.references :provider, null: false, foreign_key: { to_table: :users }
    t.string   :title, null: false
    t.text     :description, null: false
    t.string   :category, null: false
    t.string   :requirements, null: false
    t.integer  :cost, null: false, default: 0
    t.boolean  :online, null: false, default: false
    t.string   :location
    t.boolean  :transport_support, null: false, default: false
    t.boolean  :beginner_ok, null: false, default: false
    t.integer  :duration_minutes, null: false
    t.datetime :starts_at
    t.text     :join_info
    t.integer  :review_status, null: false, default: 0
    t.timestamps
  end

  create_table :help_requests do |t|
    t.references :user, null: false, foreign_key: true
    t.string   :title, null: false
    t.text     :body
    t.string   :category, null: false
    t.json     :barriers, null: false, default: []
    t.integer  :review_status, null: false, default: 0
    t.timestamps
  end

  create_table :proposals do |t|
    t.references :help_request, null: false, foreign_key: true
    t.references :provider, null: false, foreign_key: { to_table: :users }
    t.string   :title, null: false
    t.text     :description, null: false
    t.integer  :cost, null: false, default: 0
    t.boolean  :online, null: false, default: true
    t.integer  :duration_minutes, null: false
    t.string   :schedule, null: false
    t.text     :join_info, null: false
    t.integer  :status, null: false, default: 0
    t.integer  :review_status, null: false, default: 0
    t.timestamps
  end

  create_table :entries do |t|
    t.references :user, null: false, foreign_key: true
    t.references :opportunity, null: false, foreign_key: true
    t.references :help_request, foreign_key: true
    t.integer  :status, null: false, default: 0
    t.timestamps
    t.index [ :user_id, :opportunity_id ], unique: true
  end

  create_table :reports do |t|
    t.references :reporter, null: false, foreign_key: { to_table: :users }
    t.references :reportable, polymorphic: true, null: false
    t.text     :reason, null: false
    t.datetime :resolved_at
    t.timestamps
  end
end
end
