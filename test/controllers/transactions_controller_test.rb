require "test_helper"

class TransactionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    post session_path, params: { email_address: "alex@example.com", password: "password123" }
  end

  test "creates an account-scoped transaction" do
    assert_difference("users(:alex).transactions.count") do
      post transactions_path, params: { transaction: { description: "Coffee", amount: 4.75, kind: "expense", occurred_on: Date.current, category_id: categories(:food).id } }
    end
    assert_redirected_to transactions_path(month: Date.current.strftime("%Y-%m"))
  end

  test "cannot edit another user's transaction" do
    foreign = users(:sam).transactions.create!(description: "Private", amount: 10, kind: "expense", occurred_on: Date.current, category: categories(:sam_food))
    get edit_transaction_path(foreign)
    assert_response :not_found
  end
end
