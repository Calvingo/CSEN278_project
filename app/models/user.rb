class User < ApplicationRecord
  has_secure_password
  has_one :cart, dependent: :destroy
  has_many :orders, dependent: :restrict_with_error
  normalizes :email, with: ->(email) { email.strip.downcase }
  normalizes :name, with: ->(name) { name.strip }
  validates :name, presence: true, length: { maximum: 80 }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }, length: { maximum: 254 }
  validates :password, length: { minimum: 10 }, allow_nil: true
end
