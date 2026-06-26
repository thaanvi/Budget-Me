require "test_helper"

class BudgetTest < ActiveSupport::TestCase
  test "normalizes month and calculates spending" do
    budget = budgets(:food_budget)
    budget.month = Date.current.end_of_month
    budget.validate
    assert_equal Date.current.beginning_of_month, budget.month
    assert_equal 75.5.to_d, budget.spent
  end

  test "accepts the abbreviated value from an HTML month input" do
    budget = budgets(:food_budget)
    budget.month = "2027-04"
    assert_equal Date.new(2027, 4, 1), budget.month
  end

  test "only allows one category budget per month" do
    duplicate = users(:alex).budgets.new(category: categories(:food), amount: 200, month: Date.current)
    assert_not duplicate.valid?
    assert duplicate.errors[:category_id].any?
  end
end
