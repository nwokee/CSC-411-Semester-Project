class Laboratory < ApplicationRecord
  has_many :lab_tests, dependent: :destroy
  has_many :lab_orders, dependent: :restrict_with_error

  validates :name,         presence: true
  validates :adapter_type, presence: true, inclusion: { in: %w[rest file] }
  validates :order_format, presence: true, inclusion: { in: %w[json hl7] }
  validates :result_format, presence: true, inclusion: { in: %w[json hl7] }
  validates :endpoint_url, presence: true, if: -> { adapter_type == "rest" }

  scope :active, -> { where(active: true) }
end
