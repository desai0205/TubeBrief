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

ActiveRecord::Schema[8.1].define(version: 2025_06_22_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "video_summaries", force: :cascade do |t|
    t.text "action_items"
    t.datetime "created_at", null: false
    t.text "error_message"
    t.text "important_topics"
    t.text "key_takeaways"
    t.text "short_summary"
    t.string "status", default: "pending", null: false
    t.string "title"
    t.text "transcript"
    t.datetime "updated_at", null: false
    t.string "video_id", null: false
    t.string "youtube_url", null: false
    t.index ["created_at"], name: "index_video_summaries_on_created_at"
    t.index ["status"], name: "index_video_summaries_on_status"
    t.index ["video_id"], name: "index_video_summaries_on_video_id"
  end
end
