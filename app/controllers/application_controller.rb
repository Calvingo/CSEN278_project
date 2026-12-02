class ApplicationController < ActionController::Base
  helper_method :current_user, :current_cart
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  private

  def current_user
    return @current_user if defined?(@current_user)
    @current_user = User.find_by(id: session[:user_id])
  end

  def current_cart
    @current_cart ||= if current_user
      current_user.cart || current_user.create_cart!
    else
      cart = Cart.where(user_id: nil).find_by(id: session[:cart_id]) || Cart.create!
      session[:cart_id] = cart.id
      cart
    end
  end

  def require_login
    redirect_to login_path, alert: "Please log in to continue." unless current_user
  end

  def require_admin
    return if current_user&.admin?
    render "shared/forbidden", status: :forbidden
  end

  def log_in(user)
    guest_cart = current_cart unless current_user
    reset_session
    session[:user_id] = user.id
    @current_user = user
    @current_cart = nil
    current_cart.merge_from!(guest_cart) if guest_cart
  end

  def not_found
    render "shared/not_found", status: :not_found
  end
end
