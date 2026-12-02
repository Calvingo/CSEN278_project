class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :line_items, dependent: :destroy

  def subtotal
    line_items.includes(:product).sum { |item| item.product.price * item.quantity }
  end

  def item_count
    line_items.sum(:quantity)
  end

  def shipping
    subtotal >= 75 || line_items.empty? ? 0.to_d : 5.to_d
  end

  def total
    subtotal + shipping
  end

  def merge_from!(guest_cart)
    return if guest_cart.id == id
    transaction do
      guest_cart.line_items.includes(:product).each do |incoming|
        next unless incoming.product.available?
        item = line_items.find_or_initialize_by(product: incoming.product)
        item.quantity = [item.persisted? ? item.quantity + incoming.quantity : incoming.quantity, incoming.product.stock, 99].min
        item.product_name = incoming.product.name
        item.unit_price = incoming.product.price
        item.save!
      end
      guest_cart.destroy!
    end
  end
end
