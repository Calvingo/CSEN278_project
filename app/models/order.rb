class Order < ApplicationRecord
  belongs_to :user
  has_many :line_items, dependent: :destroy
  validates :name, presence: true, length: { maximum: 80 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, length: { maximum: 254 }
  validates :address, presence: true, length: { minimum: 10, maximum: 500 }
  validates :subtotal, :shipping, numericality: { greater_than_or_equal_to: 0 }
  scope :recent, -> { order(created_at: :desc, id: :desc) }

  def total
    subtotal + shipping
  end

  def number
    "FW-#{id.to_s.rjust(5, '0')}"
  end
end
