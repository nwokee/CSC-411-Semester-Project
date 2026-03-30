class Doctor < ApplicationRecord
  has_secure_password

  has_many :lab_orders, dependent: :destroy

  ROLES = %w[doctor admin].freeze

  validates :name,  presence: true
  validates :npi,   presence: true, uniqueness: true, format: { with: /\A\d{10}\z/, message: "must be 10 digits" }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role,  inclusion: { in: ROLES }

  def admin?  = role == "admin"
  def doctor? = role == "doctor"
end
