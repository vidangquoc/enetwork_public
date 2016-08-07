# encoding: UTF-8
# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 20160807024739) do

  create_table "administrators", force: true do |t|
    t.string   "email"
    t.string   "hashed_password"
    t.string   "salt"
    t.string   "role"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "answers", force: true do |t|
    t.integer  "question_id"
    t.string   "content"
    t.datetime "deleted_at"
  end

  add_index "answers", ["deleted_at"], name: "index_answers_on_deleted_at", using: :btree

  create_table "app_logs", force: true do |t|
    t.string   "log_type"
    t.text     "content"
    t.datetime "created_at"
    t.text     "device"
  end

  create_table "articles", force: true do |t|
    t.string "title"
    t.text   "content"
  end

  create_table "common_word_meaning_groups", force: true do |t|
    t.string "name"
  end

  create_table "common_word_meanings", force: true do |t|
    t.integer "common_word_id"
    t.string  "content"
    t.string  "word_type"
    t.text    "meaning"
    t.boolean "selected",                     default: false
    t.string  "type_name"
    t.integer "popularity",                   default: 1
    t.integer "common_word_meaning_group_id"
  end

  create_table "common_words", force: true do |t|
    t.string  "content"
    t.string  "word_type"
    t.string  "meaning"
    t.text    "context"
    t.integer "meaning_finding_times", default: 0
    t.boolean "meaning_fetched",       default: false
  end

  create_table "compliments", force: true do |t|
    t.string  "from"
    t.string  "for_task"
    t.string  "for_gender"
    t.string  "content"
    t.integer "for_correctness_level"
  end

  create_table "delayed_jobs", force: true do |t|
    t.integer  "priority",   default: 0
    t.integer  "attempts",   default: 0
    t.text     "handler"
    t.text     "last_error"
    t.datetime "run_at"
    t.datetime "locked_at"
    t.datetime "failed_at"
    t.string   "locked_by"
    t.string   "queue"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "delayed_jobs", ["priority", "run_at"], name: "delayed_jobs_priority", using: :btree

  create_table "device_keys", force: true do |t|
    t.integer  "user_id"
    t.string   "key"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "platform"
  end

  create_table "espinita_audits", force: true do |t|
    t.integer  "auditable_id"
    t.string   "auditable_type"
    t.integer  "user_id"
    t.string   "user_type"
    t.text     "audited_changes"
    t.string   "comment"
    t.integer  "version"
    t.string   "action"
    t.string   "remote_address"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "espinita_audits", ["auditable_id", "auditable_type"], name: "index_espinita_audits_on_auditable_id_and_auditable_type", using: :btree
  add_index "espinita_audits", ["user_id", "user_type"], name: "index_espinita_audits_on_user_id_and_user_type", using: :btree

  create_table "example_alternatives", force: true do |t|
    t.integer  "example_id"
    t.string   "content"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "examples", force: true do |t|
    t.integer  "point_id"
    t.string   "content"
    t.string   "meaning"
    t.integer  "sound_id"
    t.integer  "grammar_point_id"
    t.datetime "deleted_at"
    t.datetime "updated_at"
  end

  add_index "examples", ["deleted_at"], name: "index_examples_on_deleted_at", using: :btree

  create_table "friend_teasers", force: true do |t|
    t.string  "teasing_phase"
    t.boolean "is_active"
    t.integer "selected_times", default: 0
  end

  create_table "friendships", force: true do |t|
    t.integer  "user_id"
    t.integer  "friend_id"
    t.datetime "created_on"
  end

  add_index "friendships", ["friend_id"], name: "index_friendships_on_friend_id", using: :btree
  add_index "friendships", ["user_id"], name: "index_friendships_on_user_id", using: :btree

  create_table "grammar_points", force: true do |t|
    t.integer  "lesson_id"
    t.string   "content"
    t.datetime "deleted_at"
    t.datetime "updated_at"
  end

  add_index "grammar_points", ["deleted_at"], name: "index_grammar_points_on_deleted_at", using: :btree

  create_table "invitations", force: true do |t|
    t.integer  "sender_id"
    t.string   "receiver_email"
    t.datetime "created_on"
  end

  add_index "invitations", ["sender_id"], name: "index_invitations_on_sender_id", using: :btree

  create_table "lessons", force: true do |t|
    t.string   "name"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "syllabus_id"
    t.string   "video_url"
    t.text     "content"
    t.integer  "position"
    t.boolean  "active",           default: false
    t.datetime "deleted_at"
    t.integer  "master_lesson_id"
    t.integer  "article_id"
  end

  add_index "lessons", ["deleted_at"], name: "index_lessons_on_deleted_at", using: :btree

  create_table "levels", force: true do |t|
    t.string   "name"
    t.string   "image"
    t.datetime "deleted_at"
    t.integer  "highest_score", default: 0
  end

  add_index "levels", ["deleted_at"], name: "index_levels_on_deleted_at", using: :btree
  add_index "levels", ["highest_score"], name: "index_levels_on_highest_score", using: :btree

  create_table "notifications", force: true do |t|
    t.string   "type"
    t.integer  "from_user_id"
    t.integer  "to_user_id"
    t.boolean  "is_processed",  default: false
    t.text     "data"
    t.datetime "defer_until"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "from_event_id"
  end

  create_table "points", force: true do |t|
    t.integer  "list_id"
    t.integer  "lesson_id"
    t.boolean  "is_standard",             default: true
    t.string   "content"
    t.string   "point_type"
    t.string   "meaning_in_english"
    t.string   "meaning"
    t.integer  "sound_id"
    t.integer  "sound2_id"
    t.boolean  "sound_verified",          default: true
    t.integer  "main_example_id"
    t.boolean  "is_valid",                default: false
    t.datetime "deleted_at"
    t.integer  "position"
    t.string   "split_content"
    t.string   "image"
    t.string   "google_search_key"
    t.string   "pronunciation"
    t.text     "possible_pronunciations"
    t.boolean  "is_private",              default: false
    t.integer  "adding_user_id"
    t.boolean  "is_supporting",           default: false
    t.datetime "updated_at"
  end

  add_index "points", ["content"], name: "index_points_on_content", using: :btree
  add_index "points", ["deleted_at"], name: "index_points_on_deleted_at", using: :btree

  create_table "push_notifications", force: true do |t|
    t.integer  "to_user_id"
    t.string   "message"
    t.boolean  "sent",           default: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.text     "to_device_keys"
    t.string   "platform"
  end

  create_table "questions", force: true do |t|
    t.integer  "point_id"
    t.string   "content"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.boolean  "is_valid",                       default: false
    t.integer  "right_answer_id"
    t.datetime "deleted_at"
    t.integer  "right_answer_explanation_id"
    t.string   "right_answer_explanation_parts"
    t.integer  "grammar_point_id"
    t.string   "question_type",                  default: "choosing"
    t.string   "answer",                         default: ""
  end

  add_index "questions", ["deleted_at"], name: "index_questions_on_deleted_at", using: :btree

  create_table "review_skills", force: true do |t|
    t.integer "review_id"
    t.integer "skill",                      limit: 1
    t.integer "reviewed_times",             limit: 2, default: 0
    t.integer "effectively_reviewed_times", limit: 2, default: 0
    t.integer "reminded_times",             limit: 2, default: 0
    t.date    "review_due_date"
    t.date    "last_reviewed_date"
  end

  create_table "reviews", force: true do |t|
    t.integer "user_id"
    t.integer "point_id"
    t.boolean "is_active", default: true
  end

  add_index "reviews", ["user_id", "point_id", "is_active"], name: "index_reviews_on_user_id_and_point_id_and_is_active", using: :btree

  create_table "right_answer_explanations", force: true do |t|
    t.integer "lesson_id"
    t.string  "explanation"
  end

  create_table "rpush_apps", force: true do |t|
    t.string   "name",                                null: false
    t.string   "environment"
    t.text     "certificate"
    t.string   "password"
    t.integer  "connections",             default: 1, null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "type",                                null: false
    t.string   "auth_key"
    t.string   "client_id"
    t.string   "client_secret"
    t.string   "access_token"
    t.datetime "access_token_expiration"
  end

  create_table "rpush_feedback", force: true do |t|
    t.string   "device_token", limit: 64, null: false
    t.datetime "failed_at",               null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "app_id"
  end

  add_index "rpush_feedback", ["device_token"], name: "index_rpush_feedback_on_device_token", using: :btree

  create_table "rpush_notifications", force: true do |t|
    t.integer  "badge"
    t.string   "device_token",      limit: 64
    t.string   "sound",                              default: "default"
    t.text     "alert"
    t.text     "data"
    t.integer  "expiry",                             default: 86400
    t.boolean  "delivered",                          default: false,     null: false
    t.datetime "delivered_at"
    t.boolean  "failed",                             default: false,     null: false
    t.datetime "failed_at"
    t.integer  "error_code"
    t.text     "error_description"
    t.datetime "deliver_after"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.boolean  "alert_is_json",                      default: false
    t.string   "type",                                                   null: false
    t.string   "collapse_key"
    t.boolean  "delay_while_idle",                   default: false,     null: false
    t.text     "registration_ids",  limit: 16777215
    t.integer  "app_id",                                                 null: false
    t.integer  "retries",                            default: 0
    t.string   "uri"
    t.datetime "fail_after"
    t.boolean  "processing",                         default: false,     null: false
    t.integer  "priority"
    t.text     "url_args"
    t.string   "category"
    t.boolean  "content_available",                  default: false
    t.text     "notification"
  end

  add_index "rpush_notifications", ["app_id", "delivered", "failed", "deliver_after"], name: "index_rapns_notifications_multi", using: :btree
  add_index "rpush_notifications", ["delivered", "failed"], name: "index_rpush_notifications_multi", using: :btree

  create_table "sessions", force: true do |t|
    t.string   "session_id", null: false
    t.text     "data"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "sessions", ["session_id"], name: "index_sessions_on_session_id", unique: true, using: :btree
  add_index "sessions", ["updated_at"], name: "index_sessions_on_updated_at", using: :btree

  create_table "slow_queries", force: true do |t|
    t.float    "duration"
    t.text     "query"
    t.datetime "created_at"
  end

  create_table "slow_requests", force: true do |t|
    t.string   "controller"
    t.string   "action"
    t.float    "duration"
    t.float    "db_runtime"
    t.float    "view_runtime"
    t.text     "params"
    t.datetime "created_at"
  end

  create_table "sounds", force: true do |t|
    t.string   "for_content"
    t.binary   "ogg"
    t.binary   "mp3"
    t.boolean  "fetched",       default: false
    t.integer  "fetched_times", default: 0
    t.datetime "updated_at"
  end

  create_table "syllabuses", force: true do |t|
    t.string   "name"
    t.integer  "syllabus_order"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "taken_test_items", force: true do |t|
    t.integer "taken_test_id"
    t.integer "question_id"
    t.integer "chosen_answer_id"
  end

  create_table "taken_tests", force: true do |t|
    t.integer "user_id"
    t.date    "created_on"
    t.boolean "is_passed"
    t.boolean "finished",   default: false
    t.integer "lesson_id"
  end

  create_table "user_actions", force: true do |t|
    t.integer  "user_id"
    t.string   "type"
    t.text     "data"
    t.datetime "created_at"
  end

  create_table "user_configs", force: true do |t|
    t.integer "user_id"
    t.boolean "remind_already_mastering", default: false
  end

  create_table "user_events", force: true do |t|
    t.integer  "user_id"
    t.string   "type"
    t.text     "data"
    t.datetime "created_at"
    t.integer  "from_action_id"
  end

  create_table "user_points", force: true do |t|
    t.integer "user_id",                    default: 0
    t.integer "point_id",                   default: 0
    t.integer "reviewed_times",             default: 0
    t.integer "effectively_reviewed_times", default: 0
    t.date    "review_due_date"
    t.date    "last_reviewed_date"
    t.integer "reminded_times",             default: 0
  end

  create_table "users", force: true do |t|
    t.string   "first_name"
    t.string   "middle_name"
    t.string   "last_name"
    t.string   "email"
    t.string   "hashed_password"
    t.string   "salt"
    t.date     "birthday"
    t.string   "gender"
    t.integer  "status",                     default: 0
    t.string   "confirmation_hash"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "level_id"
    t.integer  "current_lesson_id"
    t.date     "test_passed_date"
    t.string   "avatar"
    t.string   "image_of_beloved"
    t.string   "relationship_to_beloved"
    t.boolean  "image_of_beloved_ready",     default: false
    t.integer  "score",                      default: 0
    t.string   "user_type",                  default: "normal"
    t.string   "hashed_recovering_password"
  end

  add_index "users", ["email"], name: "index_users_on_email", using: :btree

  create_table "word_variations", force: true do |t|
    t.integer "point_id"
    t.string  "content"
  end

end
