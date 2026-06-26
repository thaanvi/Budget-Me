require "test_helper"

class TransactionTest < ActiveSupport::TestCase
  test "category must belong to the transaction user" do
    transaction = users(:alex).transactions.new(description: "Coffee", amount: 4, kind: "expense", occurred_on: Date.current, category: categories(:sam_food))
    assert_not transaction.valid?
    assert_includes transaction.errors[:category], "must belong to your account"
  end

  test "monthly scopes separate income and expenses" do
    transactions = users(:alex).transactions.in_month(Date.current)
    assert_equal 2500.to_d, transactions.income.sum(:amount)
    assert_equal 75.5.to_d, transactions.expense.sum(:amount)
  end
end
