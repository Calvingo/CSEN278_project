class LineItemsController < ApplicationController
  def create
    product = Product.find(params[:product_id])
    quantity = Integer(params[:quantity].to_s, exception: false)
    unless quantity&.between?(1, 99)
      return redirect_to product, alert: "Choose a quantity between 1 and 99."
    end
    current_cart.with_lock do
      item = current_cart.line_items.find_or_initialize_by(product: product)
      item.quantity = item.persisted? ? item.quantity + quantity : quantity
      item.assign_attributes(product_name: product.name, unit_price: product.price)
      if item.save
        redirect_to cart_path, notice: "#{product.name} added to your cart."
      else
        redirect_to product, alert: item.errors.full_messages.to_sentence
      end
    end
  end

  def update
    item = current_cart.line_items.find(params[:id])
    quantity = Integer(params[:quantity].to_s, exception: false)
    if item.update(quantity: quantity)
      redirect_to cart_path, notice: "Cart updated."
    else
      redirect_to cart_path, alert: item.errors.full_messages.to_sentence
    end
  end

  def destroy
    current_cart.line_items.find(params[:id]).destroy!
    redirect_to cart_path, notice: "Item removed."
  end
end
