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

ActiveRecord::Schema.define(version: 20131025143417) do

  create_table "admin_users", force: true do |t|
    t.string   "first_name",       default: "",    null: false
    t.string   "last_name",        default: "",    null: false
    t.string   "role",                             null: false
    t.string   "email",                            null: false
    t.boolean  "status",           default: false
    t.string   "token",                            null: false
    t.string   "salt",                             null: false
    t.string   "crypted_password",                 null: false
    t.string   "preferences"
    t.datetime "created_at",                       null: false
    t.datetime "updated_at",                       null: false
  end

  add_index "admin_users", ["email"], name: "index_admin_users_on_email", unique: true, using: :btree

  create_table "administrators", force: true do |t|
    t.string   "email"
    t.string   "hashed_password"
    t.string   "salt"
    t.string   "role"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "answers", force: true do |t|
    t.integer "question_id"
    t.string  "content"
    t.boolean "is_right",    default: false
  end

  create_table "categories", force: true do |t|
    t.string   "name"
    t.integer  "position"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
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
    t.datetime "created_at",             null: false
    t.datetime "updated_at",             null: false
  end

  add_index "delayed_jobs", ["priority", "run_at"], name: "delayed_jobs_priority", using: :btree

  create_table "examples", force: true do |t|
    t.integer "point_id"
    t.string  "content"
    t.string  "meaning"
    t.boolean "is_main",  default: false
    t.integer "sound_id"
  end

  create_table "friendships", force: true do |t|
    t.integer  "user_id"
    t.integer  "friend_id"
    t.datetime "created_on"
  end

  add_index "friendships", ["friend_id"], name: "index_friendships_on_friend_id", using: :btree
  add_index "friendships", ["user_id"], name: "index_friendships_on_user_id", using: :btree

  create_table "invitations", force: true do |t|
    t.integer  "sender_id"
    t.string   "receiver_email"
    t.datetime "created_on"
  end

  add_index "invitations", ["sender_id"], name: "index_invitations_on_sender_id", using: :btree

  create_table "lessons", force: true do |t|
    t.string   "name"
    t.datetime "created_at",                 null: false
    t.datetime "updated_at",                 null: false
    t.integer  "level_id"
    t.string   "video_url"
    t.text     "content"
    t.integer  "position"
    t.boolean  "active",     default: false
  end

  create_table "levels", force: true do |t|
    t.string  "name"
    t.integer "number", default: 1
    t.string  "image"
  end

  create_table "lists", force: true do |t|
    t.string   "name"
    t.boolean  "is_standard"
    t.integer  "list_order"
    t.datetime "created_at",  null: false
    t.datetime "updated_at",  null: false
  end

  create_table "points", force: true do |t|
    t.integer "list_id"
    t.integer "lesson_id"
    t.boolean "is_standard",        default: true
    t.string  "content"
    t.integer "category_id"
    t.string  "point_type"
    t.string  "meaning_in_english"
    t.string  "meaning"
    t.integer "sound_id"
    t.integer "sound2_id"
    t.boolean "sound_verified",     default: true
    t.integer "main_example_id"
    t.boolean "is_valid",           default: false
  end

  create_table "questions", force: true do |t|
    t.integer  "point_id"
    t.string   "content"
    t.datetime "created_at",                      null: false
    t.datetime "updated_at",                      null: false
    t.boolean  "is_valid",        default: false
    t.integer  "right_answer_id"
  end

  create_table "sounds", force: true do |t|
    t.string  "for_content"
    t.binary  "ogg"
    t.binary  "mp3"
    t.boolean "fetched",       default: false
    t.integer "fetched_times", default: 0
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
    t.string   "nickname"
    t.string   "hashed_password"
    t.string   "salt"
    t.date     "birthday"
    t.string   "gender"
    t.integer  "status",            default: 0
    t.string   "confirmation_hash"
    t.datetime "created_at",                    null: false
    t.datetime "updated_at",                    null: false
    t.integer  "level_id"
    t.integer  "current_lesson_id"
    t.date     "test_passed_date"
    t.string   "avatar"
  end

  add_index "users", ["email"], name: "index_users_on_email", using: :btree
  add_index "users", ["nickname"], name: "index_users_on_nickname", using: :btree

end
