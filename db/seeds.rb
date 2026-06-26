demo = User.find_or_create_by!(email_address: "demo@budgetme.test") do |user|
  user.name = "Demo User"
  user.password = "password123"
  user.password_confirmation = "password123"
end

categories = {
  "Salary" => "#8B6F47", "Housing" => "#6F4E37", "Food" => "#A26745",
  "Transport" => "#9C7A5B", "Fun" => "#B08968", "Other" => "#C2A878"
}.to_h { |name, color| [ name, demo.categories.find_or_create_by!(name: name) { |category| category.color = color } ] }

month = Date.current.beginning_of_month
[
  [ "Monthly salary", 5_200, "income", month + 1.day, "Salary" ],
  [ "Rent", 1_650, "expense", month + 2.days, "Housing" ],
  [ "Groceries", 126.42, "expense", month + 5.days, "Food" ],
  [ "Train pass", 90, "expense", month + 7.days, "Transport" ],
  [ "Dinner with friends", 68.20, "expense", month + 9.days, "Fun" ]
].each do |description, amount, kind, occurred_on, category|
  demo.transactions.find_or_create_by!(description: description, occurred_on: occurred_on) do |transaction|
    transaction.amount = amount
    transaction.kind = kind
    transaction.category = categories.fetch(category)
  end
end

{ "Housing" => 1_700, "Food" => 500, "Transport" => 250, "Fun" => 300 }.each do |category, amount|
  demo.budgets.find_or_create_by!(category: categories.fetch(category), month: month) { |budget| budget.amount = amount }
end

puts "Demo account: demo@budgetme.test / password123"
