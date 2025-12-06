# == Schema Information
#
# Table name: exercise_set_templates
#
# Set definitions within a workout template (percentages, rep schemes)
#
class ExerciseSetTemplate < ApplicationRecord
  belongs_to :workout_template
  belongs_to :exercise
  
  enum :phase, {
    main: 0,
    supplemental: 1,
    accessory: 2
  }, prefix: true
  
  validates :position, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :sets_count, presence: true, numericality: { greater_than: 0 }
  validates :reps, presence: true, numericality: { greater_than: 0 }
  validates :percentage, numericality: { greater_than: 0, less_than_or_equal_to: 1.5 }, allow_nil: true
  
  default_scope { order(:phase, :position) }
  
  # Display reps as range or single value
  def reps_display
    if reps_max.present? && reps_max != reps
      "#{reps}-#{reps_max}"
    elsif amrap?
      "#{reps}+"
    else
      reps.to_s
    end
  end
  
  # Calculate weight from training max
  def calculate_weight(training_max)
    return nil unless percentage.present?
    (training_max * percentage).round_to_nearest(2.5)
  end
end

# Add round_to_nearest helper
class Numeric
  def round_to_nearest(increment)
    (self / increment).round * increment
  end
end
