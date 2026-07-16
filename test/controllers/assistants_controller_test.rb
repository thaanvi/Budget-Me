require "test_helper"

class AssistantsControllerTest < ActionDispatch::IntegrationTest
  setup do
    post session_path, params: { email_address: "alex@example.com", password: "password123" }
  end

  test "answers an authenticated user" do
    post assistant_path, params: { message: "Summarize this month" }, as: :json

    assert_response :success
    assert_includes response.parsed_body["message"], "$2,500.00"
  end

  test "creates a confirmed transaction and audit entry" do
    assert_difference([ "users(:alex).transactions.count", "users(:alex).assistant_actions.count" ]) do
      post assistant_transactions_path, params: {
        transaction: { description: "Lunch", amount: 12.5, kind: "expense", occurred_on: Date.current, category_id: categories(:food).id },
        source_message: "Spent $12.50 on lunch"
      }, as: :json
    end

    assert_response :created
  end

  test "rejects another user's category" do
    assert_no_difference("users(:alex).transactions.count") do
      post assistant_transactions_path, params: {
        transaction: { description: "Private", amount: 10, kind: "expense", occurred_on: Date.current, category_id: categories(:sam_food).id }
      }, as: :json
    end

    assert_response :not_found
  end
end
