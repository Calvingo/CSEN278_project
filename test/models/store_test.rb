require "test_helper"

class StoreTest < ActiveSupport::TestCase
  setup { build_catalog }

  test "user normalizes email and hashes passwords" do
    user = User.create!(name: " New User ", email: " NEW@EXAMPLE.COM ", password: "GoodPassword123")
    assert_equal "new@example.com", user.email
    assert_equal "New User", user.name
    assert user.authenticate("GoodPassword123")
    assert_not_equal "GoodPassword123", user.password_digest
    assert_not User.new(name: "Again", email: "NEW@example.com", password: "GoodPassword123").valid?
    assert_not User.new(name: "Short", email: "short@example.com", password: "short").valid?
  end

  test "invalid catalog values are rejected" do
    @product.assign_attributes(price: -1, stock: -2, artwork: "../../secret", name: "")
    assert_not @product.valid?
    assert @product.errors[:price].present?
    assert @product.errors[:stock].present?
    assert @product.errors[:artwork].present?
    assert_not Category.new(name: " desk ").valid?
  end

  test "a category with products and an ordered product cannot be deleted" do
    assert_not @category.destroy
    place_order
    assert_not @product.destroy
    assert_equal 1, Order.count
  end

  test "checkout moves cart items into a user order and decrements stock" do
    order = place_order(@user, @product, 2)
    assert_equal @user, order.user
    assert_equal 36.to_d, order.subtotal
    assert_equal 5.to_d, order.shipping
    assert_equal 41.to_d, order.total
    assert_equal 18, @product.reload.stock
    assert_empty @user.cart.line_items
    assert_nil order.line_items.first.cart_id
  end

  test "completed order keeps original price and name" do
    order = place_order
    @product.update!(name: "Renamed Journal", price: 99)
    item = order.line_items.first
    assert_equal "Test Journal", item.product_name
    assert_equal 18.to_d, item.total
    assert_equal 23.to_d, order.reload.total
  end

  test "checkout uses current price and gives free shipping at 75 dollars" do
    cart = @user.create_cart!
    cart.line_items.create!(product: @product, product_name: @product.name, unit_price: 1, quantity: 3)
    @product.update!(price: 25)
    order = @user.orders.new(name: "Alex", email: @user.email, address: "500 Sample Street, Santa Clara")
    Checkout.call(cart: cart, order: order)
    assert_equal 75.to_d, order.total
    assert_equal 0.to_d, order.shipping
    assert_equal 25.to_d, order.line_items.first.unit_price
  end

  test "stock failure rolls back every item and the order" do
    other_product = Product.create!(name: "Last Mug", description: "A ceramic mug.", price: 24, stock: 2, category: @category, artwork: "mug")
    cart = @user.create_cart!
    [@product, other_product].each { |p| cart.line_items.create!(product: p, product_name: p.name, unit_price: p.price, quantity: 2) }
    other_product.update!(stock: 0)
    order = @user.orders.new(name: "Alex", email: @user.email, address: "500 Sample Street, Santa Clara")
    assert_no_difference "Order.count" do
      assert_raises(Checkout::Error) { Checkout.call(cart: cart, order: order) }
    end
    assert_equal 20, @product.reload.stock
    assert_equal 2, cart.line_items.count
    assert cart.line_items.all? { |item| item.order_id.nil? }
  end

  test "an empty cart cannot produce an order" do
    order = @user.orders.new(name: "Alex", email: @user.email, address: "500 Sample Street, Santa Clara")
    assert_raises(Checkout::Error) { Checkout.call(cart: @user.create_cart!, order: order) }
    assert_equal 0, Order.count
  end

  test "line items reject zero fractional and excessive quantities" do
    cart = @user.create_cart!
    [0, -1, 100, 1.5, 21].each do |quantity|
      item = cart.line_items.new(product: @product, product_name: @product.name, unit_price: 18, quantity: quantity)
      assert_not item.valid?, "quantity #{quantity} should be rejected"
    end
  end
end
