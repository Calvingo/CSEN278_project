# Idempotent sample data. Existing accounts, inventory and orders are preserved.
admin_password = Rails.env.production? ? ENV.fetch("SEED_ADMIN_PASSWORD") : ENV.fetch("SEED_ADMIN_PASSWORD", "AdminDemo!2026")
demo_password = Rails.env.production? ? ENV.fetch("SEED_DEMO_PASSWORD") : ENV.fetch("SEED_DEMO_PASSWORD", "Fieldwork!2026")

[
  ["Morgan Admin", "admin@fieldwork.example", admin_password, true],
  ["Alex Chen", "alex@fieldwork.example", demo_password, false],
  ["Sam Rivera", "sam@fieldwork.example", demo_password, false]
].each do |name, email, password, admin|
  User.find_or_create_by!(email: email) do |user|
    user.assign_attributes(name: name, password: password, password_confirmation: password, admin: admin)
  end
end

categories = {
  "Desk essentials" => "A considered workspace starts with a few useful things. Make a little room for focus.",
  "Daily rituals" => "Small objects for slower mornings, fresh starts, and the moments in between.",
  "On the move" => "Ready for the commute, the coffee run, and wherever your day takes you."
}.map do |name, description|
  [name, Category.find_or_create_by!(name: name) { |category| category.description = description }]
end.to_h

[
  ["Field Notes Journal", "Desk essentials", 18, 35, "notebook", "A quiet place for your next big idea. This cloth-bound journal has 160 lined pages, a lay-flat spine, and an elastic closure. Made for the notes, lists, and sketches of everyday life."],
  ["Arc Desk Lamp", "Desk essentials", 68, 15, "lamp", "A little light, right where you need it. An adjustable metal shade and a weighted base bring warm, focused light to your workspace. Finished in a soft sage green."],
  ["Everyday Ceramic Mug", "Daily rituals", 24, 30, "mug", "Start with something warm. A generously sized 12 oz ceramic mug with an easy-grip handle and a matte terracotta finish. Dishwasher safe and ready for your morning ritual."],
  ["Brass Everyday Pen", "Desk essentials", 16, 45, "pen", "For thoughts worth keeping. A refillable ballpoint pen with a satisfying weight and a brushed brass finish that develops character with use. Includes black ink."],
  ["Carryall Canvas Tote", "On the move", 32, 25, "bag", "Your day, in one bag. Sturdy cotton canvas, comfortable handles, and an inside pocket for the little things. Folds flat when the day is done."],
  ["Quiet Hours Clock", "Desk essentials", 42, 12, "clock", "Keep time without the noise. A warm wood frame surrounds a clear, minimal dial with a silent sweep movement. A simple companion for a more focused day."],
  ["Oak Catchall Tray", "Daily rituals", 28, 20, "tray", "A home for the things you set down. This gently rounded oak tray gathers your keys, cards, and desk essentials in one place. Each piece has its own natural grain."],
  ["Go Anywhere Bottle", "On the move", 30, 28, "bottle", "A fresh start, wherever you are. A 20 oz insulated stainless steel bottle with a leak-resistant lid and a soft sage finish. Made to go with you, day after day."]
].each do |name, category, price, stock, artwork, description|
  Product.find_or_create_by!(name: name) do |product|
    product.assign_attributes(category: categories.fetch(category), price: price, stock: stock, artwork: artwork, description: description)
  end
end

[["alex@fieldwork.example", "Field Notes Journal", 2], ["sam@fieldwork.example", "Carryall Canvas Tote", 1]].each do |email, name, quantity|
  user = User.find_by!(email: email)
  next if user.orders.exists?
  cart = user.cart || user.create_cart!
  # Do not disturb an existing shopper's cart when seeds are run again.
  next if cart.line_items.exists?
  product = Product.find_by!(name: name)
  cart.line_items.create!(product: product, product_name: product.name, unit_price: product.price, quantity: quantity)
  Checkout.call(cart: cart, order: user.orders.new(name: user.name, email: user.email, address: "500 Demo Lane\nSanta Clara, CA 95053"))
end
puts "Fieldwork seed data ready: #{User.count} users, #{Category.count} categories, #{Product.count} products, #{Order.count} orders."
