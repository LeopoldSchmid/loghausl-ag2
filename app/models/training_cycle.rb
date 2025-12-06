# == Schema Information
#
# Table name: training_cycles
#
# An active training cycle for a user
#
class TrainingCycle < ApplicationRecord
  belongs_to :user
  belongs_to :program_template
  
  has_many :planned_workouts, dependent: :destroy
  
  enum :status, {
    active: 0,
    paused: 1,
    completed: 2,
    abandoned: 3
  }, prefix: true
  
  validates :start_date, presence: true
  validates :current_week, presence: true, numericality: { greater_than: 0 }
  validate :only_one_active_cycle, on: :create
  
  scope :active, -> { status_active }
  scope :for_user, ->(user) { where(user: user) }
  
  # Get training max for an exercise
  def training_max_for(exercise_name)
    key = exercise_name.to_s.downcase.gsub(/\s+/, '_')
    training_maxes[key]&.to_f
  end
  
  # Set training max for an exercise
  def set_training_max(exercise_name, weight)
    key = exercise_name.to_s.downcase.gsub(/\s+/, '_')
    self.training_maxes = training_maxes.merge(key => weight)
  end
  
  # Generate planned workouts for this cycle
  def generate_planned_workouts!
    TrainingCycleGenerator.new(self).generate!
  end
  
  # Get today's planned workout
  def todays_workout
    planned_workouts.status_pending.where(scheduled_date: Date.current).first
  end
  
  # Get next pending workout
  def next_workout
    planned_workouts.status_pending.order(:week_number, :day_number).first
  end
  
  # Progress to next week
  def advance_week!
    return false unless current_week < program_template.weeks_per_cycle
    
    update!(current_week: current_week + 1)
  end
  
  private
  
  def only_one_active_cycle
    if user&.training_cycles&.active&.exists?
      errors.add(:base, "You already have an active training cycle")
    end
  end
end
