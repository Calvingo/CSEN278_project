class LineItem < ApplicationRecord
  belongs_to :cart, optional: true
  belongs_to :order, optional: true
  belongs_to :product
  validates :product_name, presence: true
  validates :quantity, numericality: { only_integer: true, in: 1..99 }
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }
  validate :exactly_one_owner
  validate :stock_available, if: :cart_id?

  def total
    (cart_id? ? product.price : unit_price) * quantity
  end

  private

  def exactly_one_owner
    errors.add(:base, "An item must belong to either a cart or an order.") unless cart.present? ^ order.present?
  end

  def stock_available
    if product && quantity.is_a?(Integer) && quantity > product.stock
      errors.add(:quantity, "exceeds the available stock (#{product.stock}).")
    end
  end
end
