class Product < ApplicationRecord
  ARTWORKS = %w[notebook lamp mug pen bag clock tray bottle].freeze
  belongs_to :category
  has_many :line_items, dependent: :restrict_with_error
  normalizes :name, with: ->(name) { name.strip }
  validates :name, presence: true, length: { maximum: 100 }
  validates :description, presence: true, length: { maximum: 3000 }
  validates :price, numericality: { greater_than_or_equal_to: 0, less_than: 100000 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100000 }
  validates :artwork, inclusion: { in: ARTWORKS }

  def self.search(query)
    where("LOWER(products.name) LIKE ?", "%#{sanitize_sql_like(query.downcase)}%")
  end

  def available?
    stock.positive?
  end
end
