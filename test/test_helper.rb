ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
ActiveModel::SecurePassword.min_cost = true

class ActiveSupport::TestCase
  def build_catalog
    @category = Category.create!(name: "Desk", description: "Things for work")
    @product = Product.create!(name: "Test Journal", description: "A useful notebook for everyday ideas.", price: 18, stock: 20, category: @category, artwork: "notebook")
    @user = User.create!(name: "Alex", email: "alex@example.com", password: "GoodPassword123")
    @other = User.create!(name: "Sam", email: "sam@example.com", password: "GoodPassword123")
    @admin = User.create!(name: "Admin", email: "admin@example.com", password: "GoodPassword123", admin: true)
  end

  def place_order(user = @user, product = @product, quantity = 1)
    cart = user.cart || user.create_cart!
    cart.line_items.create!(product: product, product_name: product.name, unit_price: product.price, quantity: quantity)
    Checkout.call(cart: cart, order: user.orders.new(name: user.name, email: user.email, address: "500 Demo Lane, Santa Clara, CA 95053"))
  end
end

class ActionDispatch::IntegrationTest
  def login_as(user)
    post login_path, params: { email: user.email, password: "GoodPassword123" }
    assert_redirected_to root_path
  end
end
