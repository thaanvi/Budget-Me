require "test_helper"

class BudgetAssistantTest < ActiveSupport::TestCase
  setup do
    @assistant = BudgetAssistant.new(user: users(:alex), today: Date.current)
  end

  test "summarizes the current month" do
    result = @assistant.reply("Summarize this month")

    assert_includes result.message, "$2,500.00"
    assert_includes result.message, "$75.50"
  end

  test "answers category spending questions" do
    result = @assistant.reply("How much did I spend on Food?")

    assert_includes result.message, "$75.50"
    assert_includes result.message, "Food"
  end

  test "drafts but does not create a transaction" do
    assert_no_difference("users(:alex).transactions.count") do
      result = @assistant.reply("Spent $24 on Food today")

      assert_equal "24.0", result.draft[:amount]
      assert_equal categories(:food).id, result.draft[:category_id]
    end
  end

  test "does not read another user's categories" do
    result = @assistant.reply("How much did I spend on Sam Food?")

    assert_not_includes result.message, "Private"
  end
end
