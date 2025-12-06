# == Schema Information
#
# Table name: personal_records
#
# Track personal records for quick lookup
#
class PersonalRecord < ApplicationRecord
  belongs_to :user
  belongs_to :exercise
  belongs_to :set_log
  
  enum :record_type, {
    weight_x_reps: 0,  # Best weight for given reps
    e1rm: 1,           # Best estimated 1RM
    rep_max: 2         # Most reps at given weight
  }, prefix: true
  
  validates :achieved_on, presence: true
  validates :weight, presence: true, if: -> { record_type_weight_x_reps? || record_type_e1rm? }
  validates :reps, presence: true, if: -> { record_type_weight_x_reps? || record_type_rep_max? }
  
  scope :for_exercise, ->(exercise) { where(exercise: exercise) }
  scope :recent, -> { order(achieved_on: :desc) }
  
  # Display string
  def display
    case record_type
    when 'weight_x_reps'
      "#{weight} kg × #{reps}"
    when 'e1rm'
      "E1RM: #{e1rm.round(1)} kg"
    when 'rep_max'
      "#{reps} reps @ #{weight} kg"
    end
  end
end
