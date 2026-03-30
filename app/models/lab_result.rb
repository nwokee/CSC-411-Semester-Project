class LabResult < ApplicationRecord
  belongs_to :lab_order

  STATUSES = %w[preliminary final corrected cancelled].freeze

  validates :status, inclusion: { in: STATUSES }

  after_create :mark_order_resulted

  def acknowledged? = acknowledged_at.present?

  private

  def mark_order_resulted
    lab_order.update!(status: "resulted", resulted_at: Time.current)
    AuditLog.create!(
      action:        "result_received",
      resource_type: "LabResult",
      resource_id:   id,
      metadata:      { lab_order_id: lab_order_id, status: status, abnormal: abnormal_flag }
    )
  end
end
