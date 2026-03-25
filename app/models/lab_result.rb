class LabResult < ApplicationRecord
  belongs_to :lab_order

  STATUSES = %w[preliminary final corrected cancelled].freeze

  validates :status, inclusion: { in: STATUSES }

  after_create :mark_order_resulted

  private

  def mark_order_resulted
    lab_order.update!(status: "resulted", resulted_at: Time.current)
  end
end
