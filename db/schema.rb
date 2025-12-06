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

ActiveRecord::Schema[8.1].define(version: 2025_12_06_130000) do
  create_table "exercise_set_templates", force: :cascade do |t|
    t.boolean "amrap", default: false
    t.datetime "created_at", null: false
    t.integer "exercise_id", null: false
    t.json "modifiers", default: {}
    t.decimal "percentage", precision: 5, scale: 2
    t.integer "phase", default: 0, null: false
    t.integer "position", default: 0, null: false
    t.integer "reps", default: 5, null: false
    t.integer "reps_max"
    t.integer "sets_count", default: 3, null: false
    t.datetime "updated_at", null: false
    t.integer "week_number"
    t.integer "workout_template_id", null: false
    t.index ["exercise_id"], name: "index_exercise_set_templates_on_exercise_id"
    t.index ["workout_template_id", "position"], name: "idx_on_workout_template_id_position_2159b7abb5"
    t.index ["workout_template_id"], name: "index_exercise_set_templates_on_workout_template_id"
  end

  create_table "exercises", force: :cascade do |t|
    t.integer "category", default: 0, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "equipment", default: 0, null: false
    t.boolean "is_system", default: false
    t.json "muscle_groups", default: []
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["category"], name: "index_exercises_on_category"
    t.index ["equipment"], name: "index_exercises_on_equipment"
    t.index ["name"], name: "index_exercises_on_name"
    t.index ["user_id", "name"], name: "index_exercises_on_user_id_and_name", unique: true, where: "user_id IS NOT NULL"
    t.index ["user_id"], name: "index_exercises_on_user_id"
  end

  create_table "personal_records", force: :cascade do |t|
    t.date "achieved_on", null: false
    t.datetime "created_at", null: false
    t.decimal "e1rm", precision: 6, scale: 2
    t.integer "exercise_id", null: false
    t.integer "record_type", null: false
    t.integer "reps"
    t.integer "set_log_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.decimal "weight", precision: 6, scale: 2
    t.index ["exercise_id"], name: "index_personal_records_on_exercise_id"
    t.index ["set_log_id"], name: "index_personal_records_on_set_log_id"
    t.index ["user_id", "exercise_id", "record_type"], name: "idx_on_user_id_exercise_id_record_type_6569408033"
    t.index ["user_id"], name: "index_personal_records_on_user_id"
  end

  create_table "planned_sets", force: :cascade do |t|
    t.boolean "amrap", default: false
    t.datetime "created_at", null: false
    t.integer "exercise_id", null: false
    t.decimal "percentage", precision: 5, scale: 2
    t.integer "phase", default: 0, null: false
    t.integer "planned_workout_id", null: false
    t.integer "position", null: false
    t.integer "reps_max"
    t.integer "set_number", null: false
    t.integer "target_reps", null: false
    t.datetime "updated_at", null: false
    t.decimal "weight", precision: 6, scale: 2
    t.index ["exercise_id"], name: "index_planned_sets_on_exercise_id"
    t.index ["planned_workout_id", "position", "set_number"], name: "idx_on_planned_workout_id_position_set_number_0ef1caba27"
    t.index ["planned_workout_id"], name: "index_planned_sets_on_planned_workout_id"
  end

  create_table "planned_workouts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "day_number", null: false
    t.date "scheduled_date"
    t.integer "status", default: 0
    t.integer "training_cycle_id", null: false
    t.datetime "updated_at", null: false
    t.integer "week_number", null: false
    t.integer "workout_template_id"
    t.index ["training_cycle_id", "week_number", "day_number"], name: "idx_on_training_cycle_id_week_number_day_number_66dd4b1610", unique: true
    t.index ["training_cycle_id"], name: "index_planned_workouts_on_training_cycle_id"
    t.index ["workout_template_id"], name: "index_planned_workouts_on_workout_template_id"
  end

  create_table "program_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "days_per_week", default: 4
    t.text "description"
    t.boolean "is_system", default: false
    t.string "name", null: false
    t.json "settings", default: {}
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.integer "weeks_per_cycle", default: 4
    t.index ["name"], name: "index_program_templates_on_name"
    t.index ["user_id"], name: "index_program_templates_on_user_id"
  end

  create_table "set_logs", force: :cascade do |t|
    t.decimal "bar_weight", precision: 5, scale: 2, default: "20.0"
    t.datetime "created_at", null: false
    t.integer "equipment", default: 0
    t.integer "exercise_id", null: false
    t.boolean "is_pr", default: false
    t.datetime "logged_at"
    t.text "notes"
    t.integer "phase", default: 0
    t.integer "planned_set_id"
    t.integer "reps_completed", null: false
    t.integer "rpe"
    t.integer "set_number", null: false
    t.datetime "updated_at", null: false
    t.decimal "weight", precision: 6, scale: 2, null: false
    t.integer "workout_log_id", null: false
    t.index ["exercise_id", "is_pr"], name: "index_set_logs_on_exercise_id_and_is_pr"
    t.index ["exercise_id"], name: "index_set_logs_on_exercise_id"
    t.index ["planned_set_id"], name: "index_set_logs_on_planned_set_id"
    t.index ["workout_log_id", "set_number"], name: "index_set_logs_on_workout_log_id_and_set_number"
    t.index ["workout_log_id"], name: "index_set_logs_on_workout_log_id"
  end

  create_table "training_cycles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "current_week", default: 1
    t.date "end_date"
    t.string "name"
    t.integer "program_template_id", null: false
    t.date "start_date", null: false
    t.integer "status", default: 0
    t.json "training_maxes", default: {}
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["program_template_id"], name: "index_training_cycles_on_program_template_id"
    t.index ["user_id", "status"], name: "index_training_cycles_on_user_id_and_status"
    t.index ["user_id"], name: "index_training_cycles_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name"
    t.string "password_digest", null: false
    t.json "preferences", default: {}
    t.integer "unit_preference", default: 0
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  create_table "workout_logs", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "duration_seconds"
    t.string "name"
    t.text "notes"
    t.integer "planned_workout_id"
    t.integer "rating"
    t.datetime "started_at", null: false
    t.json "stats", default: {}
    t.integer "status", default: 0
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["planned_workout_id"], name: "index_workout_logs_on_planned_workout_id"
    t.index ["status"], name: "index_workout_logs_on_status"
    t.index ["user_id", "started_at"], name: "index_workout_logs_on_user_id_and_started_at"
    t.index ["user_id"], name: "index_workout_logs_on_user_id"
  end

  create_table "workout_templates", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "day_number", null: false
    t.string "name"
    t.integer "program_template_id", null: false
    t.datetime "updated_at", null: false
    t.integer "workout_type", default: 0
    t.index ["program_template_id", "day_number"], name: "index_workout_templates_on_program_template_id_and_day_number", unique: true
    t.index ["program_template_id"], name: "index_workout_templates_on_program_template_id"
  end

  add_foreign_key "exercise_set_templates", "exercises"
  add_foreign_key "exercise_set_templates", "workout_templates"
  add_foreign_key "exercises", "users"
  add_foreign_key "personal_records", "exercises"
  add_foreign_key "personal_records", "set_logs"
  add_foreign_key "personal_records", "users"
  add_foreign_key "planned_sets", "exercises"
  add_foreign_key "planned_sets", "planned_workouts"
  add_foreign_key "planned_workouts", "training_cycles"
  add_foreign_key "planned_workouts", "workout_templates"
  add_foreign_key "program_templates", "users"
  add_foreign_key "set_logs", "exercises"
  add_foreign_key "set_logs", "planned_sets"
  add_foreign_key "set_logs", "workout_logs"
  add_foreign_key "training_cycles", "program_templates"
  add_foreign_key "training_cycles", "users"
  add_foreign_key "workout_logs", "planned_workouts"
  add_foreign_key "workout_logs", "users"
  add_foreign_key "workout_templates", "program_templates"
end
