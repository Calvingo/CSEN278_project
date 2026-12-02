class CreateStore < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.boolean :admin, null: false, default: false
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :categories do |t|
      t.string :name, null: false
      t.text :description, null: false, default: ""
      t.timestamps
    end
    add_index :categories, :name, unique: true

    create_table :products do |t|
      t.references :category, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :stock, null: false, default: 0
      t.string :artwork, null: false, default: "notebook"
      t.timestamps
    end
    add_check_constraint :products, "price >= 0", name: "products_nonnegative_price"
    add_check_constraint :products, "stock >= 0", name: "products_nonnegative_stock"

    create_table :carts do |t|
      t.references :user, foreign_key: true, index: { unique: true }
      t.timestamps
    end

    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false
      t.text :address, null: false
      t.decimal :subtotal, precision: 10, scale: 2, null: false
      t.decimal :shipping, precision: 10, scale: 2, null: false
      t.timestamps
    end

    create_table :line_items do |t|
      t.references :cart, foreign_key: true
      t.references :order, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.string :product_name, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.integer :quantity, null: false, default: 1
      t.timestamps
    end
    add_index :line_items, [:cart_id, :product_id], unique: true
    add_check_constraint :line_items, "quantity BETWEEN 1 AND 99", name: "line_items_valid_quantity"
    add_check_constraint :line_items, "unit_price >= 0", name: "line_items_nonnegative_price"
    add_check_constraint :line_items, "(cart_id IS NULL) != (order_id IS NULL)", name: "line_items_one_owner"
  end
end
