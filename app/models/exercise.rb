# == Schema Information
#
# Table name: exercises
#
# Exercise library including both system defaults and user-created exercises
#
class Exercise < ApplicationRecord
  belongs_to :user, optional: true  # nil = system exercise
  
  has_many :exercise_set_templates, dependent: :restrict_with_error
  has_many :planned_sets, dependent: :restrict_with_error
  has_many :set_logs, dependent: :restrict_with_error
  has_many :personal_records, dependent: :destroy
  
  enum :category, {
    main: 0,           # Main compound lifts (Squat, Bench, Deadlift, OHP)
    supplemental: 1,   # BBB sets, FSL, etc.
    accessory: 2       # Assistance work
  }, prefix: true
  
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
  
  validates :name, presence: true
  validates :name, uniqueness: { scope: :user_id }, if: -> { user_id.present? }
  validates :category, presence: true
  validates :equipment, presence: true
  
  scope :system_exercises, -> { where(is_system: true) }
  scope :user_exercises, ->(user) { where(user: user) }
  scope :available_for, ->(user) { where(user_id: [nil, user.id]) }
  scope :main_lifts, -> { category_main }
  scope :accessories, -> { category_accessory }
  
  # Default bar weight based on equipment type
  def default_bar_weight
    case equipment
    when 'barbell' then 20.0
    when 'dumbbell' then 0.0
    else 0.0
    end
  end
  
  # Multiplier for plate calculations
  def plate_multiplier
    equipment_barbell? ? 2 : 1
  end
end
