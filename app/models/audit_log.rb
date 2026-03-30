class AuditLog < ApplicationRecord
  belongs_to :doctor, optional: true

  validates :action, :resource_type, presence: true

  scope :for_resource, ->(type, id) { where(resource_type: type, resource_id: id) }
  scope :by_doctor, ->(doctor_id) { where(doctor_id: doctor_id) }
end
