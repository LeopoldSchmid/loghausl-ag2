# == Schema Information
#
# Table name: workout_templates
#
# Days within a program (e.g., "Squat Day", "Bench Day")
#
class WorkoutTemplate < ApplicationRecord
  belongs_to :program_template
  
  has_many :exercise_set_templates, dependent: :destroy
  has_many :planned_workouts, dependent: :nullify
  
  enum :workout_type, {
    main_lift_day: 0,
    accessory_day: 1,
    deload_day: 2,
    test_day: 3
  }, prefix: true
  
  validates :day_number, presence: true, 
            numericality: { greater_than: 0 },
            uniqueness: { scope: :program_template_id }
  
  default_scope { order(:day_number) }
  
  def display_name
    name.presence || "Day #{day_number}"
  end
end
