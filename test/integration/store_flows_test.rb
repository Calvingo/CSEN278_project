require "test_helper"

class StoreFlowsTest < ActionDispatch::IntegrationTest
  setup { build_catalog }

  test "public pages render and product detail has add to cart" do
    [root_path, products_path, categories_path, category_path(@category), signup_path, login_path, cart_path].each do |path|
      get path
      assert_response :success
      assert_select "html[lang=en]"
    end
    get product_path(@product)
    assert_response :success
    assert_select "form[action=?] input[type=submit]", line_items_path, value: /Add to Cart/
  end

  test "search category filtering and sorting use request parameters" do
    second_category = Category.create!(name: "Rituals")
    mug = Product.create!(name: "Ceramic Mug", description: "A warm start.", price: 24, stock: 10, artwork: "mug", category: second_category)
    get products_path, params: { q: "journal" }
    assert_select ".product-card h3", text: "Test Journal"
    assert_select ".product-card h3", text: "Ceramic Mug", count: 0
    get products_path, params: { category_id: second_category.id }
    assert_select ".product-card h3", text: mug.name
    assert_select ".product-card", count: 1
    get products_path, params: { sort: "price_high" }
    assert_select ".product-card h3" do |nodes|
      assert_equal ["Ceramic Mug", "Test Journal"], nodes.map(&:text)
    end
    get products_path, params: { q: "%' OR 1=1 --" }
    assert_select ".product-card", count: 0
  end

  test "signup cannot elevate role and session persists until logout" do
    post users_path, params: { user: { name: "Pat", email: " PAT@EXAMPLE.COM ", password: "GoodPassword123", password_confirmation: "GoodPassword123", admin: true } }
    assert_redirected_to root_path
    assert_not User.find_by!(email: "pat@example.com").admin?
    get orders_path
    assert_response :success
    delete logout_path
    get orders_path
    assert_redirected_to login_path
  end

  test "invalid signup and login show useful errors" do
    post users_path, params: { user: { name: "", email: "bad", password: "short", password_confirmation: "different" } }
    assert_response :unprocessable_entity
    assert_select ".form-errors"
    post login_path, params: { email: @user.email, password: "wrong" }
    assert_response :unprocessable_entity
    assert_select "[role=alert]", text: /Email or password is incorrect/
  end

  test "guest cart survives login and merges with a saved cart" do
    saved = @user.create_cart!
    saved.line_items.create!(product: @product, product_name: @product.name, unit_price: 18, quantity: 1)
    post line_items_path, params: { product_id: @product.id, quantity: 2 }
    assert_redirected_to cart_path
    login_as(@user)
    assert_equal 3, saved.reload.line_items.first.quantity
    get cart_path
    assert_response :success
    assert_select "input[name=quantity][value='3']"
  end

  test "guest sessions have separate carts" do
    post line_items_path, params: { product_id: @product.id, quantity: 2 }
    other_browser = open_session
    other_browser.get cart_path
    other_browser.assert_select ".cart-item", count: 0
    get cart_path
    assert_select ".cart-item", count: 1
  end

  test "cart update remove and clear work" do
    login_as(@user)
    post line_items_path, params: { product_id: @product.id, quantity: 1 }
    item = @user.cart.line_items.first
    patch line_item_path(item), params: { quantity: 3 }
    assert_equal 3, item.reload.quantity
    delete line_item_path(item)
    assert_empty @user.cart.line_items
    post line_items_path, params: { product_id: @product.id, quantity: 1 }
    delete cart_path
    assert_empty @user.cart.line_items
  end

  test "users cannot modify another users cart" do
    item = @other.create_cart!.line_items.create!(product: @product, product_name: @product.name, unit_price: 18, quantity: 2)
    login_as(@user)
    patch line_item_path(item), params: { quantity: 1 }
    assert_response :not_found
    delete line_item_path(item)
    assert_response :not_found
    assert_equal 2, item.reload.quantity
  end

  test "invalid quantities and sold out products do not change cart" do
    login_as(@user)
    ["1.5", "abc", "0", "-1", "100", "21"].each do |quantity|
      assert_no_difference "LineItem.count" do
        post line_items_path, params: { product_id: @product.id, quantity: quantity }
      end
      assert_redirected_to @product
    end
    @product.update!(stock: 0)
    get product_path(@product)
    assert_select "input[type=submit][disabled]"
    assert_no_difference "LineItem.count" do
      post line_items_path, params: { product_id: @product.id, quantity: 1 }
    end
  end

  test "checkout assigns authenticated user and ignores submitted prices" do
    login_as(@user)
    post line_items_path, params: { product_id: @product.id, quantity: 2 }
    get new_order_path
    assert_response :success
    assert_difference "Order.count", 1 do
      post orders_path, params: { order: { name: "Alex", email: @user.email, address: "500 Sample Street, Santa Clara", user_id: @other.id, subtotal: 0, shipping: 0 } }
    end
    order = Order.last
    assert_equal @user, order.user
    assert_equal 41.to_d, order.total
    assert_redirected_to order
    follow_redirect!
    assert_select "h1", text: "Good things, confirmed."
    assert_no_difference "Order.count" do
      post orders_path, params: { order: { name: "Alex", email: @user.email, address: "500 Sample Street, Santa Clara" } }
    end
  end

  test "invalid checkout keeps cart and shows validation errors" do
    login_as(@user)
    post line_items_path, params: { product_id: @product.id, quantity: 1 }
    assert_no_difference "Order.count" do
      post orders_path, params: { order: { name: "", email: "bad", address: "short" } }
    end
    assert_response :unprocessable_entity
    assert_select ".form-errors"
    assert_equal 1, @user.cart.line_items.count
  end

  test "order history is private and admins can see all orders" do
    own = place_order
    other = place_order(@other)
    login_as(@user)
    get orders_path
    assert_select "a", text: own.number
    assert_select "a", text: other.number, count: 0
    get order_path(other)
    assert_response :not_found
    delete logout_path
    login_as(@admin)
    get orders_path
    assert_select "a", text: own.number
    assert_select "a", text: other.number
    get order_path(other)
    assert_response :success
  end

  test "order dates use Pacific time across midnight and daylight saving time" do
    login_as(@user)
    [
      [Time.utc(2026, 12, 1, 1, 30), "November 30, 2026 at 05:30 PM PST", "Nov 30, 2026"],
      [Time.utc(2026, 7, 1, 1, 30), "June 30, 2026 at 06:30 PM PDT", "Jun 30, 2026"]
    ].each do |timestamp, detail_date, history_date|
      travel_to(timestamp) do
        order = place_order
        get order_path(order)
        assert_response :success
        assert_select "p", text: "#{order.number} · Placed #{detail_date}"
        get orders_path
        assert_select ".order-card", text: /#{order.number}/ do
          assert_select ".eyebrow", text: history_date
        end
      end
    end
  end

  test "guests and regular users cannot manage catalog" do
    [nil, @user].each do |user|
      login_as(user) if user
      get new_product_path
      assert_response :forbidden
      post products_path, params: { product: { name: "Bad" } }
      assert_response :forbidden
      patch product_path(@product), params: { product: { price: 0 } }
      assert_response :forbidden
      delete product_path(@product)
      assert_response :forbidden
      get new_category_path
      assert_response :forbidden
      post categories_path, params: { category: { name: "Bad" } }
      assert_response :forbidden
      patch category_path(@category), params: { category: { name: "Bad" } }
      assert_response :forbidden
      delete category_path(@category)
      assert_response :forbidden
    end
    assert_equal 18.to_d, @product.reload.price
  end

  test "admin can create read update and delete products and categories" do
    login_as(@admin)
    get new_category_path
    assert_response :success
    post categories_path, params: { category: { name: "Travel", description: "On the go" } }
    category = Category.find_by!(name: "Travel")
    get category_path(category)
    assert_response :success
    get edit_category_path(category)
    assert_response :success
    patch category_path(category), params: { category: { name: "On the move" } }
    assert_equal "On the move", category.reload.name
    get new_product_path
    assert_response :success
    post products_path, params: { product: { name: "Travel Bottle", description: "For everyday hydration", category_id: category.id, price: 30, stock: 5, artwork: "bottle" } }
    product = Product.find_by!(name: "Travel Bottle")
    get edit_product_path(product)
    assert_response :success
    patch product_path(product), params: { product: { price: 32 } }
    assert_equal 32.to_d, product.reload.price
    delete product_path(product)
    assert_not Product.exists?(product.id)
    delete category_path(category)
    assert_not Category.exists?(category.id)
  end

  test "invalid admin forms preserve errors and catalog" do
    login_as(@admin)
    post products_path, params: { product: { name: "", price: -1, stock: -1, category_id: @category.id } }
    assert_response :unprocessable_entity
    assert_select ".form-errors"
    post categories_path, params: { category: { name: "" } }
    assert_response :unprocessable_entity
    patch product_path(@product), params: { product: { price: -10 } }
    assert_response :unprocessable_entity
    assert_equal 18.to_d, @product.reload.price
  end

  test "user supplied HTML is escaped" do
    @product.update!(name: "<script>alert(1)</script>")
    get product_path(@product)
    assert_response :success
    assert_select "script", count: 0
    assert_includes response.body, "&lt;script&gt;alert(1)&lt;/script&gt;"
  end
end
