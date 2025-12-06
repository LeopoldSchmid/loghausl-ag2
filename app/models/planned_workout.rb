# == Schema Information
#
# Table name: planned_workouts
#
# Specific workouts scheduled within a training cycle
#
class PlannedWorkout < ApplicationRecord
  belongs_to :training_cycle
  belongs_to :workout_template, optional: true
  
  has_many :planned_sets, dependent: :destroy
  has_one :workout_log, dependent: :nullify
  
  enum :status, {
    pending: 0,
    completed: 1,
    skipped: 2
  }, prefix: true
  
  validates :week_number, presence: true, numericality: { greater_than: 0 }
  validates :day_number, presence: true, numericality: { greater_than: 0 }
  validates :week_number, uniqueness: { scope: [:training_cycle_id, :day_number] }
  
  scope :for_week, ->(week) { where(week_number: week) }
  scope :upcoming, -> { status_pending.order(:week_number, :day_number) }
  
  delegate :program_template, to: :training_cycle
  
  # Display name for the workout
  def display_name
    workout_template&.display_name || "Week #{week_number}, Day #{day_number}"
  end
  
  # Check if this is today's workout
  def today?
    scheduled_date == Date.current
  end
  
  # Main exercise for this workout
  def main_exercise
    planned_sets.phase_main.first&.exercise
  end
  
  # Group sets by phase
  def sets_by_phase
    planned_sets.group_by(&:phase)
  end
  
  # Mark as completed
  def complete!
    update!(status: :completed)
  end
  
  # Mark as skipped
  def skip!
    update!(status: :skipped)
  end
end
