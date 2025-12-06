# 5/3/1 Workout Logger - Database Schema
# This migration creates the core tables for the workout logging app

class CreateCoreTables < ActiveRecord::Migration[8.0]
  def change
    #=============================================
    # EXERCISES
    # The exercise library - both system defaults and user-created
    #=============================================
    create_table :exercises do |t|
      t.string :name, null: false
      t.integer :category, null: false, default: 0  # main, supplemental, accessory
      t.integer :equipment, null: false, default: 0 # barbell, dumbbell, cable, bodyweight, etc.
      t.json :muscle_groups, default: []            # ['quads', 'glutes', 'hamstrings']
      t.text :description
      t.boolean :is_system, default: false          # System exercise vs user-created
      t.references :user, foreign_key: true, null: true # null = system exercise
      
      t.timestamps
    end
    
    add_index :exercises, :name
    add_index :exercises, :category
    add_index :exercises, :equipment
    add_index :exercises, [:user_id, :name], unique: true, where: 'user_id IS NOT NULL'

    #=============================================
    # PROGRAM TEMPLATES  
    # e.g., "5/3/1 Boring But Big", "Starting Strength"
    #=============================================
    create_table :program_templates do |t|
      t.string :name, null: false
      t.text :description
      t.integer :weeks_per_cycle, default: 4
      t.integer :days_per_week, default: 4
      t.boolean :is_system, default: false
      t.references :user, foreign_key: true, null: true
      t.json :settings, default: {}  # Program-specific settings
      
      t.timestamps
    end
    
    add_index :program_templates, :name

    #=============================================
    # WORKOUT TEMPLATES
    # Days within a program template (e.g., "Squat Day", "Bench Day")
    #=============================================
    create_table :workout_templates do |t|
      t.references :program_template, foreign_key: true, null: false
      t.integer :day_number, null: false  # 1, 2, 3, 4
      t.string :name                      # "Squat Day"
      t.integer :workout_type, default: 0 # main_lift_day, accessory_day, etc.
      
      t.timestamps
    end
    
    add_index :workout_templates, [:program_template_id, :day_number], unique: true

    #=============================================
    # EXERCISE SETS TEMPLATES
    # The sets within a workout template (percentages, reps)
    #=============================================
    create_table :exercise_set_templates do |t|
      t.references :workout_template, foreign_key: true, null: false
      t.references :exercise, foreign_key: true, null: false
      t.integer :position, null: false, default: 0    # Order within workout
      t.integer :phase, null: false, default: 0       # 0=main, 1=supplemental, 2=accessory
      t.integer :sets_count, null: false, default: 3
      t.integer :reps, null: false, default: 5
      t.integer :reps_max, null: true                 # For rep ranges (8-12)
      t.decimal :percentage, precision: 5, scale: 2  # e.g., 0.65, 0.75, 0.85
      t.boolean :amrap, default: false               # As Many Reps As Possible
      t.integer :week_number, null: true             # Which week this applies to (null = all)
      t.json :modifiers, default: {}                 # { "warmup": true, "joker": true }
      
      t.timestamps
    end
    
    add_index :exercise_set_templates, [:workout_template_id, :position]

    #=============================================
    # TRAINING CYCLES
    # An active cycle a user is running
    #=============================================
    create_table :training_cycles do |t|
      t.references :user, foreign_key: true, null: false
      t.references :program_template, foreign_key: true, null: false
      t.string :name                           # "5/3/1 Cycle 3"
      t.date :start_date, null: false
      t.date :end_date
      t.integer :current_week, default: 1      # Which week are we in
      t.integer :status, default: 0            # active, paused, completed, abandoned
      t.json :training_maxes, default: {}      # { "squat": 140, "bench": 100, "deadlift": 160, "ohp": 60 }
      
      t.timestamps
    end
    
    add_index :training_cycles, [:user_id, :status]

    #=============================================
    # PLANNED WORKOUTS
    # Specific workouts generated for a cycle
    #=============================================
    create_table :planned_workouts do |t|
      t.references :training_cycle, foreign_key: true, null: false
      t.references :workout_template, foreign_key: true
      t.integer :week_number, null: false      # Week 1, 2, 3, 4
      t.integer :day_number, null: false       # Day 1, 2, 3, 4
      t.date :scheduled_date
      t.integer :status, default: 0            # pending, completed, skipped
      
      t.timestamps
    end
    
    add_index :planned_workouts, [:training_cycle_id, :week_number, :day_number], unique: true

    #=============================================
    # PLANNED SETS
    # Specific sets with calculated weights
    #=============================================
    create_table :planned_sets do |t|
      t.references :planned_workout, foreign_key: true, null: false
      t.references :exercise, foreign_key: true, null: false
      t.integer :position, null: false
      t.integer :phase, null: false, default: 0
      t.integer :set_number, null: false       # 1, 2, 3...
      t.decimal :weight, precision: 6, scale: 2  # Calculated weight (e.g., 119.0)
      t.integer :target_reps, null: false
      t.integer :reps_max                       # For ranges
      t.boolean :amrap, default: false
      t.decimal :percentage, precision: 5, scale: 2
      
      t.timestamps
    end
    
    add_index :planned_sets, [:planned_workout_id, :position, :set_number]

    #=============================================
    # WORKOUT LOGS
    # Actual logged workouts
    #=============================================
    create_table :workout_logs do |t|
      t.references :user, foreign_key: true, null: false
      t.references :planned_workout, foreign_key: true, null: true  # Can be ad-hoc
      t.string :name
      t.datetime :started_at, null: false
      t.datetime :completed_at
      t.integer :duration_seconds              # Calculated after completion
      t.integer :status, default: 0            # in_progress, completed, abandoned
      t.integer :rating                        # 1-5 stars
      t.text :notes
      t.json :stats, default: {}               # { total_volume: 4890, sets_completed: 12 }
      
      t.timestamps
    end
    
    add_index :workout_logs, [:user_id, :started_at]
    add_index :workout_logs, :status

    #=============================================
    # SET LOGS
    # Individual set logs
    #=============================================
    create_table :set_logs do |t|
      t.references :workout_log, foreign_key: true, null: false
      t.references :exercise, foreign_key: true, null: false
      t.references :planned_set, foreign_key: true, null: true  # May be extra set
      t.integer :set_number, null: false
      t.integer :phase, default: 0
      t.decimal :weight, precision: 6, scale: 2, null: false
      t.integer :equipment, default: 0         # barbell, dumbbell
      t.decimal :bar_weight, precision: 5, scale: 2, default: 20.0
      t.integer :reps_completed, null: false
      t.integer :rpe                           # Rate of Perceived Exertion (1-10)
      t.boolean :is_pr, default: false
      t.datetime :logged_at
      t.text :notes
      
      t.timestamps
    end
    
    add_index :set_logs, [:workout_log_id, :set_number]
    add_index :set_logs, [:exercise_id, :is_pr]

    #=============================================
    # PERSONAL RECORDS
    # Track PRs separately for faster lookup
    #=============================================
    create_table :personal_records do |t|
      t.references :user, foreign_key: true, null: false
      t.references :exercise, foreign_key: true, null: false
      t.references :set_log, foreign_key: true, null: false
      t.integer :record_type, null: false      # weight_x_reps, e1rm, rep_max
      t.decimal :weight, precision: 6, scale: 2
      t.integer :reps
      t.decimal :e1rm, precision: 6, scale: 2  # Estimated 1RM
      t.date :achieved_on, null: false
      
      t.timestamps
    end
    
    add_index :personal_records, [:user_id, :exercise_id, :record_type]
  end
end
