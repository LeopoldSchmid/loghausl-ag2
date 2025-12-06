# == Schema Information
#
# Table name: program_templates
#
# Program definitions like "5/3/1 Boring But Big", "Starting Strength"
#
class ProgramTemplate < ApplicationRecord
  belongs_to :user, optional: true  # nil = system template
  
  has_many :workout_templates, dependent: :destroy
  has_many :training_cycles, dependent: :restrict_with_error
  
  validates :name, presence: true
  validates :weeks_per_cycle, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 12 }
  validates :days_per_week, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 7 }
  
  scope :system_templates, -> { where(is_system: true) }
  scope :user_templates, ->(user) { where(user: user) }
  scope :available_for, ->(user) { where(user_id: [nil, user.id]) }
  
  # Generate workout templates for this program
  def generate_workout_templates!
    # Override in subclasses or call from service
  end
end
