class ProductsController < ApplicationController
  before_action :require_admin, except: [:index, :show]
  before_action :set_product, only: [:show, :edit, :update, :destroy]

  def index
    @categories = Category.alphabetical
    @query = params[:q].to_s.strip.first(100)
    @category = Category.find_by(id: params[:category_id])
    @products = Product.includes(:category)
    @products = @products.search(@query) if @query.present?
    @products = @products.where(category: @category) if @category
    @sort = %w[newest price_low price_high name].include?(params[:sort]) ? params[:sort] : "newest"
    @products = @products.order({ "newest" => { created_at: :desc, id: :desc }, "price_low" => { price: :asc, id: :asc }, "price_high" => { price: :desc, id: :asc }, "name" => { name: :asc } }.fetch(@sort))
  end

  def show; end

  def new
    @product = Product.new(stock: 10, artwork: "notebook")
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to @product, notice: "Product created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @product.update(product_params)
      redirect_to @product, notice: "Product updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @product.destroy
      redirect_to products_path, notice: "Product deleted."
    else
      redirect_to @product, alert: "This product is in a cart or order and cannot be deleted. You can edit it or set its stock to zero."
    end
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :description, :price, :stock, :category_id, :artwork)
  end
end
