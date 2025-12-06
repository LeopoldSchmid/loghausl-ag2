# == Schema Information
#
# Table name: planned_sets
#
# Specific sets with calculated weights for a planned workout
#
class PlannedSet < ApplicationRecord
  belongs_to :planned_workout
  belongs_to :exercise
  
  has_one :set_log, dependent: :nullify
  
  enum :phase, {
    main: 0,
    supplemental: 1,
    accessory: 2
  }, prefix: true
  
  validates :position, presence: true
  validates :set_number, presence: true, numericality: { greater_than: 0 }
  validates :weight, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :target_reps, presence: true, numericality: { greater_than: 0 }
  
  default_scope { order(:position, :set_number) }
  
  delegate :training_cycle, to: :planned_workout
  
  # Display reps with AMRAP indicator
  def reps_display
    if reps_max.present? && reps_max != target_reps
      "#{target_reps}-#{reps_max}"
    elsif amrap?
      "#{target_reps}+"
    else
      target_reps.to_s
    end
  end
  
  # Display percentage if available
  def percentage_display
    return nil unless percentage.present?
    "#{(percentage * 100).round}%"
  end
  
  # Check if this set has been logged
  def logged?
    set_log.present?
  end
end
