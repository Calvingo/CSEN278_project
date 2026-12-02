require "test_helper"
require "capybara/rails"

class BrowserFlowTest < ActionDispatch::IntegrationTest
  setup { build_catalog }

  test "a shopper can complete the real forms from signup through order history" do
    browser = Capybara::Session.new(:rack_test, Rails.application)
    browser.visit root_path
    browser.find(".product-card h3 a", text: "Test Journal").click
    browser.fill_in "Quantity", with: 2
    browser.click_button "Add to Cart"
    assert browser.has_content?("Test Journal added to your cart.")
    browser.click_link "Log in to check out"
    browser.click_link "Create an account"
    browser.fill_in "Your name", with: "Taylor"
    browser.fill_in "Email", with: "taylor@example.com"
    browser.fill_in "Password", with: "GoodPassword123", exact: true
    browser.fill_in "Confirm password", with: "GoodPassword123"
    browser.click_button "Create account"
    browser.click_link "Bag"
    browser.click_link "Continue to checkout"
    browser.fill_in "Shipping address", with: "500 Demo Lane, Santa Clara, CA 95053"
    browser.click_button "Place demo order"
    assert browser.has_content?("Good things, confirmed.")
    assert browser.has_content?("$41.00")
    browser.click_link "My orders"
    assert browser.has_content?("FW-")
    browser.click_button "Log out"
    assert browser.has_link?("Log in")
  ensure
    browser&.reset!
  end
end
