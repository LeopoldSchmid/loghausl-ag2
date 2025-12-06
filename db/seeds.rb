# db/seeds.rb - Seed data for the workout logging app

puts "🌱 Seeding database..."

# =============================================
# EXERCISES - Main Lifts
# =============================================
puts "Creating main lift exercises..."

main_lifts = [
  { name: "Barbell Squat", category: :main, equipment: :barbell, muscle_groups: ["quads", "glutes", "hamstrings", "core"] },
  { name: "Bench Press", category: :main, equipment: :barbell, muscle_groups: ["chest", "triceps", "front_delts"] },
  { name: "Deadlift", category: :main, equipment: :barbell, muscle_groups: ["back", "glutes", "hamstrings", "traps", "core"] },
  { name: "Overhead Press", category: :main, equipment: :barbell, muscle_groups: ["shoulders", "triceps", "upper_chest"] }
]

main_lifts.each do |attrs|
  Exercise.find_or_create_by!(name: attrs[:name]) do |ex|
    ex.category = attrs[:category]
    ex.equipment = attrs[:equipment]
    ex.muscle_groups = attrs[:muscle_groups]
    ex.is_system = true
  end
end

# =============================================
# EXERCISES - Supplemental Variations
# =============================================
puts "Creating supplemental exercises..."

supplemental = [
  { name: "Front Squat", category: :supplemental, equipment: :barbell, muscle_groups: ["quads", "core", "upper_back"] },
  { name: "Paused Squat", category: :supplemental, equipment: :barbell, muscle_groups: ["quads", "glutes", "core"] },
  { name: "Close-Grip Bench Press", category: :supplemental, equipment: :barbell, muscle_groups: ["triceps", "chest"] },
  { name: "Incline Bench Press", category: :supplemental, equipment: :barbell, muscle_groups: ["upper_chest", "shoulders"] },
  { name: "Deficit Deadlift", category: :supplemental, equipment: :barbell, muscle_groups: ["back", "hamstrings", "core"] },
  { name: "Romanian Deadlift", category: :supplemental, equipment: :barbell, muscle_groups: ["hamstrings", "glutes", "back"] },
  { name: "Push Press", category: :supplemental, equipment: :barbell, muscle_groups: ["shoulders", "triceps", "legs"] }
]

supplemental.each do |attrs|
  Exercise.find_or_create_by!(name: attrs[:name]) do |ex|
    ex.category = attrs[:category]
    ex.equipment = attrs[:equipment]
    ex.muscle_groups = attrs[:muscle_groups]
    ex.is_system = true
  end
end

# =============================================
# EXERCISES - Accessories
# =============================================
puts "Creating accessory exercises..."

accessories = [
  # Back
  { name: "Pull-ups", category: :accessory, equipment: :bodyweight, muscle_groups: ["lats", "biceps", "core"] },
  { name: "Chin-ups", category: :accessory, equipment: :bodyweight, muscle_groups: ["lats", "biceps"] },
  { name: "Barbell Row", category: :accessory, equipment: :barbell, muscle_groups: ["upper_back", "lats", "biceps"] },
  { name: "Dumbbell Row", category: :accessory, equipment: :dumbbell, muscle_groups: ["lats", "upper_back"] },
  { name: "Cable Row", category: :accessory, equipment: :cable, muscle_groups: ["upper_back", "lats"] },
  { name: "Lat Pulldown", category: :accessory, equipment: :cable, muscle_groups: ["lats", "biceps"] },
  { name: "Face Pulls", category: :accessory, equipment: :cable, muscle_groups: ["rear_delts", "upper_back", "rotator_cuff"] },
  
  # Chest
  { name: "Dumbbell Bench Press", category: :accessory, equipment: :dumbbell, muscle_groups: ["chest", "triceps"] },
  { name: "Dumbbell Flyes", category: :accessory, equipment: :dumbbell, muscle_groups: ["chest"] },
  { name: "Push-ups", category: :accessory, equipment: :bodyweight, muscle_groups: ["chest", "triceps", "core"] },
  { name: "Dips", category: :accessory, equipment: :bodyweight, muscle_groups: ["chest", "triceps", "shoulders"] },
  
  # Arms
  { name: "Barbell Curl", category: :accessory, equipment: :barbell, muscle_groups: ["biceps"] },
  { name: "Dumbbell Curl", category: :accessory, equipment: :dumbbell, muscle_groups: ["biceps"] },
  { name: "Hammer Curl", category: :accessory, equipment: :dumbbell, muscle_groups: ["biceps", "brachialis"] },
  { name: "Tricep Pushdown", category: :accessory, equipment: :cable, muscle_groups: ["triceps"] },
  { name: "Skull Crushers", category: :accessory, equipment: :barbell, muscle_groups: ["triceps"] },
  { name: "Overhead Tricep Extension", category: :accessory, equipment: :dumbbell, muscle_groups: ["triceps"] },
  
  # Shoulders
  { name: "Lateral Raise", category: :accessory, equipment: :dumbbell, muscle_groups: ["side_delts"] },
  { name: "Front Raise", category: :accessory, equipment: :dumbbell, muscle_groups: ["front_delts"] },
  { name: "Rear Delt Flyes", category: :accessory, equipment: :dumbbell, muscle_groups: ["rear_delts"] },
  
  # Legs
  { name: "Leg Press", category: :accessory, equipment: :machine, muscle_groups: ["quads", "glutes"] },
  { name: "Leg Curl", category: :accessory, equipment: :machine, muscle_groups: ["hamstrings"] },
  { name: "Leg Extension", category: :accessory, equipment: :machine, muscle_groups: ["quads"] },
  { name: "Bulgarian Split Squat", category: :accessory, equipment: :dumbbell, muscle_groups: ["quads", "glutes"] },
  { name: "Lunges", category: :accessory, equipment: :dumbbell, muscle_groups: ["quads", "glutes"] },
  { name: "Calf Raises", category: :accessory, equipment: :machine, muscle_groups: ["calves"] },
  { name: "Hip Thrust", category: :accessory, equipment: :barbell, muscle_groups: ["glutes", "hamstrings"] },
  
  # Core
  { name: "Hanging Leg Raise", category: :accessory, equipment: :bodyweight, muscle_groups: ["abs", "hip_flexors"] },
  { name: "Ab Wheel", category: :accessory, equipment: :other, muscle_groups: ["abs", "core"] },
  { name: "Plank", category: :accessory, equipment: :bodyweight, muscle_groups: ["core"] },
  { name: "Cable Crunch", category: :accessory, equipment: :cable, muscle_groups: ["abs"] },
  { name: "Back Extension", category: :accessory, equipment: :bodyweight, muscle_groups: ["lower_back", "glutes"] }
]

accessories.each do |attrs|
  Exercise.find_or_create_by!(name: attrs[:name]) do |ex|
    ex.category = attrs[:category]
    ex.equipment = attrs[:equipment]
    ex.muscle_groups = attrs[:muscle_groups]
    ex.is_system = true
  end
end

# =============================================
# PROGRAM TEMPLATE: 5/3/1 Boring But Big
# =============================================
puts "Creating 5/3/1 BBB program template..."

bbb_program = ProgramTemplate.find_or_create_by!(name: "5/3/1 Boring But Big") do |pt|
  pt.description = "Jim Wendler's 5/3/1 with Boring But Big (BBB) supplemental work. 4 days per week, 4 week cycles."
  pt.weeks_per_cycle = 4
  pt.days_per_week = 4
  pt.is_system = true
  pt.settings = {
    supplemental_percentage: 0.50,
    supplemental_sets: 5,
    supplemental_reps: 10,
    tm_increase_after_cycle: { squat: 5, deadlift: 5, bench: 2.5, ohp: 2.5 }
  }
end

# Get main exercises
squat = Exercise.find_by!(name: "Barbell Squat")
bench = Exercise.find_by!(name: "Bench Press")
deadlift = Exercise.find_by!(name: "Deadlift")
ohp = Exercise.find_by!(name: "Overhead Press")

# Workout templates for 5/3/1 BBB
workout_configs = [
  { day: 1, name: "Squat Day", main: squat },
  { day: 2, name: "Bench Day", main: bench },
  { day: 3, name: "Deadlift Day", main: deadlift },
  { day: 4, name: "OHP Day", main: ohp }
]

# 5/3/1 set schemes by week
set_schemes = {
  1 => [
    { sets: 1, reps: 5, percentage: 0.65, amrap: false },
    { sets: 1, reps: 5, percentage: 0.75, amrap: false },
    { sets: 1, reps: 5, percentage: 0.85, amrap: true }
  ],
  2 => [
    { sets: 1, reps: 3, percentage: 0.70, amrap: false },
    { sets: 1, reps: 3, percentage: 0.80, amrap: false },
    { sets: 1, reps: 3, percentage: 0.90, amrap: true }
  ],
  3 => [
    { sets: 1, reps: 5, percentage: 0.75, amrap: false },
    { sets: 1, reps: 3, percentage: 0.85, amrap: false },
    { sets: 1, reps: 1, percentage: 0.95, amrap: true }
  ],
  4 => [  # Deload
    { sets: 1, reps: 5, percentage: 0.40, amrap: false },
    { sets: 1, reps: 5, percentage: 0.50, amrap: false },
    { sets: 1, reps: 5, percentage: 0.60, amrap: false }
  ]
}

workout_configs.each do |config|
  workout_template = WorkoutTemplate.find_or_create_by!(
    program_template: bbb_program,
    day_number: config[:day]
  ) do |wt|
    wt.name = config[:name]
    wt.workout_type = :main_lift_day
  end
  
  # Add main lift sets for each week
  (1..4).each do |week|
    set_schemes[week].each_with_index do |scheme, idx|
      ExerciseSetTemplate.find_or_create_by!(
        workout_template: workout_template,
        exercise: config[:main],
        position: 0,
        week_number: week,
        phase: :main,
        sets_count: scheme[:sets],
        reps: scheme[:reps],
        percentage: scheme[:percentage],
        amrap: scheme[:amrap]
      )
    end
  end
  
  # Add BBB sets (same for all weeks)
  ExerciseSetTemplate.find_or_create_by!(
    workout_template: workout_template,
    exercise: config[:main],
    position: 1,
    week_number: nil,  # All weeks
    phase: :supplemental,
    sets_count: 5,
    reps: 10,
    percentage: 0.50,
    amrap: false
  )
end

puts "✅ Seed complete!"
puts "   - #{Exercise.count} exercises"
puts "   - #{ProgramTemplate.count} program templates"
puts "   - #{WorkoutTemplate.count} workout templates"
puts "   - #{ExerciseSetTemplate.count} exercise set templates"
