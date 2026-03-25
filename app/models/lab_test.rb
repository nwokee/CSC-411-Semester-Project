class LabTest < ApplicationRecord
  belongs_to :laboratory

  has_many :lab_order_tests, dependent: :destroy
  has_many :lab_orders, through: :lab_order_tests

  validates :name, presence: true
end
