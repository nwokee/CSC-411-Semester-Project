class LabOrder < ApplicationRecord
  belongs_to :doctor
  belongs_to :laboratory

  has_many :lab_order_tests,      dependent: :destroy
  has_many :lab_tests,            through: :lab_order_tests
  has_one  :lab_result,           dependent: :destroy
  has_many :order_status_histories, dependent: :destroy

  STATUSES   = %w[draft submitted acknowledged in_progress resulted error].freeze
  PRIORITIES = %w[routine urgent stat].freeze
  DELAY_THRESHOLD = 24.hours

  validates :patient_name, presence: true
  validates :patient_dob,  presence: true
  validates :status,       inclusion: { in: STATUSES }
  validates :priority,     inclusion: { in: PRIORITIES }
  validate  :must_have_at_least_one_test

  before_update :track_status_change, if: :status_changed?

  def submittable? = draft? && lab_tests.any?
  def draft?       = status == "draft"
  def submitted?   = status == "submitted"
  def resulted?    = status == "resulted"
  def modifiable?  = %w[draft submitted].include?(status)

  def delayed?
    submitted? && submitted_at.present? && submitted_at < DELAY_THRESHOLD.ago
  end

  private

  def track_status_change
    order_status_histories.build(
      from_status: status_was,
      to_status:   status
    )
  end

  def must_have_at_least_one_test
    return unless status_changed? && status == "submitted"
    errors.add(:base, "must include at least one lab test") if lab_tests.empty?
  end
end
