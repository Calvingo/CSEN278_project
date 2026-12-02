class OrdersController < ApplicationController
  before_action :require_login

  def index
    @orders = accessible_orders.recent.includes(:user, :line_items)
  end

  def show
    @order = accessible_orders.includes(line_items: :product).find(params[:id])
  end

  def new
    return redirect_to cart_path, alert: "Add a product before checking out." if current_cart.line_items.empty?
    @order = current_user.orders.new(name: current_user.name, email: current_user.email)
  end

  def create
    @order = current_user.orders.new(params.require(:order).permit(:name, :email, :address))
    Checkout.call(cart: current_cart, order: @order)
    redirect_to @order, notice: "Your order is confirmed. Thank you!"
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  rescue Checkout::Error => error
    redirect_to cart_path, alert: error.message
  end

  private

  def accessible_orders
    current_user.admin? ? Order.all : current_user.orders
  end
end
