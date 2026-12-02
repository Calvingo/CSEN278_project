module ApplicationHelper
  def page_title(title)
    content_for(:title, title)
  end

  def product_art(product, **options)
    image_tag "#{product.artwork}.svg", { alt: product.name, class: "product-art", width: 600, height: 520, loading: "lazy" }.merge(options)
  end
end
