class CartsController < ApplicationController
  def show
    @items = current_cart.line_items.includes(:product).order(:id)
  end

  def destroy
    current_cart.line_items.destroy_all
    redirect_to cart_path, notice: "Your cart is now empty."
  end
end
