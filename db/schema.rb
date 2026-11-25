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

ActiveRecord::Schema[8.1].define(version: 2026_11_24_231754) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "boulder_photos", force: :cascade do |t|
    t.bigint "boulder_id", null: false
    t.bigint "user_id", null: false
    t.string "caption"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["boulder_id"], name: "index_boulder_photos_on_boulder_id"
    t.index ["user_id"], name: "index_boulder_photos_on_user_id"
  end

  create_table "boulder_tags", force: :cascade do |t|
    t.bigint "boulder_id", null: false
    t.bigint "tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["boulder_id", "tag_id"], name: "index_boulder_tags_on_boulder_id_and_tag_id", unique: true
    t.index ["boulder_id"], name: "index_boulder_tags_on_boulder_id"
    t.index ["tag_id"], name: "index_boulder_tags_on_tag_id"
  end

  create_table "boulders", force: :cascade do |t|
    t.integer "vgrade_range_min", null: false
    t.integer "vgrade_range_max"
    t.integer "self_grade"
    t.integer "incline"
    t.integer "rating"
    t.text "notes"
    t.string "boulder_type"
    t.string "nickname", limit: 50
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "created_by_id"
    t.index ["boulder_type"], name: "index_boulders_on_boulder_type"
    t.index ["created_by_id"], name: "index_boulders_on_created_by_id"
    t.index ["incline"], name: "index_boulders_on_incline"
    t.index ["nickname"], name: "index_boulders_on_nickname"
    t.index ["rating"], name: "index_boulders_on_rating"
    t.index ["self_grade"], name: "index_boulders_on_self_grade"
    t.index ["vgrade_range_max"], name: "index_boulders_on_vgrade_range_max"
    t.index ["vgrade_range_min"], name: "index_boulders_on_vgrade_range_min"
  end

  create_table "health_checks", force: :cascade do |t|
    t.integer "session_id", null: false
    t.integer "session_length"
    t.integer "overall_assessment"
    t.integer "finger_assessment"
    t.integer "back_assessment"
    t.integer "arms_assessment"
    t.integer "lower_body_assessment"
    t.text "notes"
    t.index ["arms_assessment"], name: "index_health_checks_on_arms_assessment"
    t.index ["back_assessment"], name: "index_health_checks_on_back_assessment"
    t.index ["finger_assessment"], name: "index_health_checks_on_finger_assessment"
    t.index ["lower_body_assessment"], name: "index_health_checks_on_lower_body_assessment"
    t.index ["overall_assessment"], name: "index_health_checks_on_overall_assessment"
    t.index ["session_id"], name: "index_health_checks_on_session_id"
    t.index ["session_length"], name: "index_health_checks_on_session_length"
  end

  create_table "session_climbs", force: :cascade do |t|
    t.integer "session_id", null: false
    t.integer "boulder_id", null: false
    t.integer "user_id", null: false
    t.integer "attempts"
    t.integer "percent_finished", null: false
    t.boolean "warmup", default: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["attempts"], name: "index_session_climbs_on_attempts"
    t.index ["boulder_id"], name: "index_session_climbs_on_boulder_id"
    t.index ["percent_finished"], name: "index_session_climbs_on_percent_finished"
    t.index ["session_id", "boulder_id"], name: "index_session_climbs_on_session_id_and_boulder_id", unique: true
    t.index ["user_id"], name: "index_session_climbs_on_user_id"
    t.index ["warmup"], name: "index_session_climbs_on_warmup"
  end

  create_table "sessions", force: :cascade do |t|
    t.date "date", null: false
    t.string "gym_name", limit: 50, null: false
    t.integer "user_id", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "duration"
    t.index ["date"], name: "index_sessions_on_date"
    t.index ["gym_name"], name: "index_sessions_on_gym_name"
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "tags", force: :cascade do |t|
    t.string "tag", limit: 45, null: false
    t.string "category", limit: 45
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category"], name: "index_tags_on_category"
    t.index ["tag"], name: "index_tags_on_tag"
  end

  create_table "users", force: :cascade do |t|
    t.string "first_name"
    t.string "last_name"
    t.string "username", limit: 40, null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "boulder_photos", "boulders"
  add_foreign_key "boulder_photos", "users"
  add_foreign_key "boulder_tags", "boulders"
  add_foreign_key "boulder_tags", "tags"
end
