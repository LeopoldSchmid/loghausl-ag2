# == Schema Information
#
# Table name: set_logs
#
# Individual set logs within a workout
#
class SetLog < ApplicationRecord
  belongs_to :workout_log
  belongs_to :exercise
  belongs_to :planned_set, optional: true  # Can be extra set
  
  has_one :personal_record, dependent: :destroy
  
  enum :equipment, {
    barbell: 0,
    dumbbell: 1,
    cable: 2,
    machine: 3,
    bodyweight: 4,
    kettlebell: 5,
    bands: 6,
    other: 7
  }, prefix: true
  
  validates :set_number, presence: true, numericality: { greater_than: 0 }
  validates :weight, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :reps_completed, presence: true, numericality: { greater_than: 0 }
  validates :rpe, numericality: { in: 1..10 }, allow_nil: true
  validates :bar_weight, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  
  before_save :set_logged_at
  after_save :check_for_pr
  
  scope :for_exercise, ->(exercise) { where(exercise: exercise) }
  scope :prs, -> { where(is_pr: true) }
  
  delegate :user, to: :workout_log
  
  # Calculate volume for this set
  def volume
    weight * reps_completed
  end
  
  # Calculate estimated 1RM using Brzycki formula
  def e1rm
    return weight if reps_completed == 1
    return nil if reps_completed > 12
    
    weight * (36.0 / (37.0 - reps_completed))
  end
  
  # Display string
  def display
    "#{weight} kg × #{reps_completed}"
  end
  
  private
  
  def set_logged_at
    self.logged_at ||= Time.current
  end
  
  def check_for_pr
    return unless saved_change_to_weight? || saved_change_to_reps_completed?
    
    # Check if this is a new PR
    previous_best = user.set_logs
                        .for_exercise(exercise)
                        .where.not(id: id)
                        .maximum(:weight)
    
    if previous_best.nil? || weight > previous_best
      update_column(:is_pr, true)
      create_personal_record!(
        user: user,
        exercise: exercise,
        record_type: :weight_x_reps,
        weight: weight,
        reps: reps_completed,
        e1rm: e1rm,
        achieved_on: logged_at.to_date
      )
    end
  end
end
