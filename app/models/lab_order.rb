class LabOrder < ApplicationRecord
  belongs_to :doctor
  belongs_to :laboratory

  has_many :lab_order_tests, dependent: :destroy
  has_many :lab_tests, through: :lab_order_tests
  has_one  :lab_result, dependent: :destroy

  STATUSES   = %w[draft submitted acknowledged in_progress resulted error].freeze
  PRIORITIES = %w[routine urgent stat].freeze

  validates :patient_name, presence: true
  validates :patient_dob,  presence: true
  validates :status,       inclusion: { in: STATUSES }
  validates :priority,     inclusion: { in: PRIORITIES }
  validate  :must_have_at_least_one_test

  def submittable?
    draft? && lab_tests.any?
  end

  def draft?        = status == "draft"
  def submitted?    = status == "submitted"
  def resulted?     = status == "resulted"

  private

  def must_have_at_least_one_test
    # Only enforce on submission, not on draft creation
    return unless status_changed? && status == "submitted"
    errors.add(:base, "must include at least one lab test") if lab_tests.empty?
  end
end
