class Checkout
  class Error < StandardError; end

  def self.call(cart:, order:)
    cart.with_lock do
      items = cart.line_items.includes(:product).to_a
      raise Error, "Your cart is empty. Add a product before checking out." if items.empty?
      order.subtotal = items.sum { |item| item.product.price * item.quantity }
      order.shipping = order.subtotal >= 75 ? 0 : 5
      order.save!
      items.each do |item|
        product = item.product
        # The conditional update prevents overselling, even when two carts check out together.
        changed = Product.where(id: product.id).where("stock >= ?", item.quantity)
          .update_all(["stock = stock - ?", item.quantity])
        raise Error, "#{product.name} no longer has enough stock. Please update your cart." unless changed == 1
        # Snapshot the price and name so later catalog edits cannot rewrite an order.
        item.update!(cart: nil, order: order, unit_price: product.price, product_name: product.name)
      end
    end
    order
  end
end
