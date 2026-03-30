class OrderStatusHistory < ApplicationRecord
  belongs_to :lab_order

  validates :to_status, presence: true
end
