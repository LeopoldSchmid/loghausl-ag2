# == Schema Information
#
# Table name: users
#
# User account with authentication
#
class User < ApplicationRecord
  has_secure_password
  
  # Associations
  has_many :exercises, dependent: :destroy  # User-created exercises
  has_many :program_templates, dependent: :destroy  # User-created templates
  has_many :training_cycles, dependent: :destroy
  has_many :workout_logs, dependent: :destroy
  has_many :set_logs, through: :workout_logs
  has_many :personal_records, dependent: :destroy
  
  # Validations
  validates :email, presence: true, 
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, on: :create
  validates :password, length: { minimum: 8 }, on: :update, allow_blank: true
  
  # Enums
  enum :unit_preference, { kg: 0, lbs: 1 }, prefix: true
  
  # Normalize email before saving
  normalizes :email, with: ->(email) { email.strip.downcase }
  
  # Get active training cycle
  def active_cycle
    training_cycles.status_active.first
  end
  
  # Get available exercises (system + own)
  def available_exercises
    Exercise.available_for(self)
  end
  
  # Get available program templates (system + own)
  def available_program_templates
    ProgramTemplate.available_for(self)
  end
  
  # Get recent workouts
  def recent_workouts(limit: 5)
    workout_logs.recent.limit(limit)
  end
  
  # Get PRs for a specific exercise
  def prs_for(exercise)
    personal_records.for_exercise(exercise).recent
  end
  
  # Get current training maxes from active cycle
  def training_maxes
    active_cycle&.training_maxes || {}
  end
  
  # Convert weight based on unit preference
  def display_weight(kg_value)
    if unit_preference_lbs?
      (kg_value * 2.20462).round(1)
    else
      kg_value
    end
  end
  
  # Weight unit label
  def weight_unit
    unit_preference_lbs? ? 'lbs' : 'kg'
  end
end
