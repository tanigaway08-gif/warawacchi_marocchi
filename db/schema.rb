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

ActiveRecord::Schema[8.1].define(version: 2026_12_04_031131) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "challenges", force: :cascade do |t|
    t.string "token", null: false
    t.integer "partner", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.integer "anger_score", default: 10, null: false
    t.date "started_on", null: false
    t.integer "day_offset", default: 0, null: false
    t.boolean "has_scale", default: false, null: false
    t.integer "cheat_days_used", default: 0, null: false
    t.string "reminder_email"
    t.integer "reminder_hour"
    t.boolean "reminder_enabled", default: false, null: false
    t.date "last_reminded_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "has_weight_scale_ready", default: false, null: false
    t.index ["status", "reminder_enabled", "reminder_hour"], name: "index_challenges_for_reminders"
    t.index ["token"], name: "index_challenges_on_token", unique: true
  end

  create_table "daily_logs", force: :cascade do |t|
    t.bigint "challenge_id", null: false
    t.integer "day_number", null: false
    t.date "logged_on", null: false
    t.boolean "is_cheat_day", default: false, null: false
    t.boolean "weighed_in", default: false, null: false
    t.boolean "ate_breakfast", default: false, null: false
    t.boolean "ate_two_veggies_each_meal", default: false, null: false
    t.boolean "ate_veggies_first", default: false, null: false
    t.boolean "measured_rice", default: false, null: false
    t.boolean "kept_rice_portion", default: false, null: false
    t.boolean "avoided_sweet_drinks", default: false, null: false
    t.boolean "ate_fermented_food", default: false, null: false
    t.boolean "kept_snacks_under_100kcal", default: false, null: false
    t.boolean "ate_homemade_lunch", default: false, null: false
    t.boolean "exercised", default: false, null: false
    t.integer "penalty_points", default: 0, null: false
    t.integer "recovery_points", default: 0, null: false
    t.integer "anger_score_before", default: 0, null: false
    t.integer "anger_score_after", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "bonus_bento", default: false, null: false
    t.boolean "ate_protein_each_meal", default: false, null: false
    t.boolean "brushed_teeth_after_meals", default: false, null: false
    t.index ["challenge_id", "day_number"], name: "index_daily_logs_on_challenge_id_and_day_number", unique: true
    t.index ["challenge_id", "logged_on"], name: "index_daily_logs_on_challenge_id_and_logged_on", unique: true
    t.index ["challenge_id"], name: "index_daily_logs_on_challenge_id"
  end

  add_foreign_key "daily_logs", "challenges"
end
