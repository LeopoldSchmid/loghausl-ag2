# == Schema Information
#
# Table name: workout_logs
#
# Actual logged workouts (completed or in-progress)
#
class WorkoutLog < ApplicationRecord
  belongs_to :user
  belongs_to :planned_workout, optional: true  # Can be ad-hoc workout
  
  has_many :set_logs, dependent: :destroy
  
  enum :status, {
    in_progress: 0,
    completed: 1,
    abandoned: 2
  }, prefix: true
  
  validates :started_at, presence: true
  validates :rating, numericality: { in: 1..5 }, allow_nil: true
  
  scope :recent, -> { order(started_at: :desc) }
  scope :completed, -> { status_completed }
  scope :for_user, ->(user) { where(user: user) }
  
  before_save :calculate_duration, if: :completed_at_changed?
  after_save :update_planned_workout_status, if: :status_completed?
  
  # Display name
  def display_name
    name.presence || planned_workout&.display_name || "Workout #{started_at.strftime('%d.%m.%Y')}"
  end
  
  # Duration in minutes
  def duration_minutes
    return nil unless duration_seconds
    (duration_seconds / 60.0).round
  end
  
  # Calculate total volume (kg lifted)
  def total_volume
    stats['total_volume'] || calculate_total_volume
  end
  
  # Calculate sets completed
  def sets_completed
    stats['sets_completed'] || set_logs.count
  end
  
  # Complete the workout
  def complete!(rating: nil, notes: nil)
    self.completed_at = Time.current
    self.status = :completed
    self.rating = rating if rating.present?
    self.notes = notes if notes.present?
    self.stats = calculate_stats
    save!
  end
  
  # Abandon the workout
  def abandon!
    self.status = :abandoned
    self.completed_at = Time.current
    save!
  end
  
  private
  
  def calculate_duration
    return unless started_at && completed_at
    self.duration_seconds = (completed_at - started_at).to_i
  end
  
  def calculate_stats
    {
      total_volume: calculate_total_volume,
      sets_completed: set_logs.count,
      exercises_count: set_logs.select(:exercise_id).distinct.count
    }
  end
  
  def calculate_total_volume
    set_logs.sum { |s| s.weight * s.reps_completed }
  end
  
  def update_planned_workout_status
    planned_workout&.complete!
  end
end
