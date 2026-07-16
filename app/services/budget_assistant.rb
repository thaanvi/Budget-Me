class BudgetAssistant
  Result = Struct.new(:message, :draft, keyword_init: true)

  def initialize(user:, today: Date.current)
    @user = user
    @today = today
  end

  def reply(raw_message)
    @raw_message = raw_message.to_s.strip
    @message = @raw_message.downcase
    return Result.new(message: "Ask me about your spending, budgets, or monthly balance.") if @message.blank?

    transaction_draft || category_spending || largest_expense || budget_status || comparison || monthly_summary || help
  end

  private

  attr_reader :user, :today, :message, :raw_message

  def transactions_for(month)
    user.transactions.in_month(month)
  end

  def monthly_summary
    return unless message.match?(/summary|summarize|income|expense|balance|this month/)

    transactions = transactions_for(today)
    income = transactions.income.sum(:amount)
    expenses = transactions.expense.sum(:amount)
    Result.new(message: "For #{today.strftime('%B')}, you have #{money(income)} in income, #{money(expenses)} in expenses, and a balance of #{money(income - expenses)}.")
  end

  def category_spending
    category = user.categories.detect { |item| message.include?(item.name.downcase) }
    return unless category && message.match?(/spend|spent|expense|cost|how much/)

    amount = transactions_for(requested_month).expense.where(category: category).sum(:amount)
    Result.new(message: "You spent #{money(amount)} on #{category.name} in #{requested_month.strftime('%B %Y')}.")
  end

  def largest_expense
    return unless message.match?(/largest|biggest|highest/) && message.match?(/expense|purchase|transaction/)

    transaction = transactions_for(requested_month).expense.order(amount: :desc).first
    text = if transaction
      "Your largest expense in #{requested_month.strftime('%B')} was #{transaction.description} for #{money(transaction.amount)}."
    else
      "You do not have any expenses in #{requested_month.strftime('%B %Y')}."
    end
    Result.new(message: text)
  end

  def budget_status
    return unless message.match?(/budget|limit|over budget/)

    budgets = user.budgets.includes(:category).where(month: requested_month.beginning_of_month)
    return Result.new(message: "You do not have any budgets set for #{requested_month.strftime('%B %Y')}.") if budgets.empty?

    details = budgets.map do |budget|
      remaining = budget.amount - budget.spent
      remaining.negative? ? "#{budget.category.name} is #{money(-remaining)} over" : "#{budget.category.name} has #{money(remaining)} left"
    end
    Result.new(message: "#{requested_month.strftime('%B')} budget check: #{details.to_sentence}.")
  end

  def comparison
    return unless message.match?(/compare|last month|previous month/)

    current = transactions_for(today).expense.sum(:amount)
    previous = transactions_for(today - 1.month).expense.sum(:amount)
    difference = current - previous
    direction = difference.positive? ? "more" : "less"
    text = difference.zero? ? "Your spending is unchanged from last month at #{money(current)}." : "You spent #{money(difference.abs)} #{direction} this month than last month (#{money(current)} vs. #{money(previous)})."
    Result.new(message: text)
  end

  def transaction_draft
    kind = if message.match?(/\b(spent|paid|bought|purchased)\b/)
      "expense"
    elsif message.match?(/\b(earned|received|income|got paid)\b/)
      "income"
    end
    amount_match = raw_message.match(/\$?([0-9]+(?:\.[0-9]{1,2})?)/)
    return unless kind && amount_match

    category = inferred_category(kind)
    return Result.new(message: "I found the amount, but I need a category. Add a category first or include its name in your message.") unless category

    amount = BigDecimal(amount_match[1])
    description = inferred_description(amount_match[0], kind)
    date = message.include?("yesterday") ? today - 1.day : today
    draft = { description: description, amount: amount.to_s("F"), kind: kind, occurred_on: date.iso8601, category_id: category.id, category_name: category.name, source_message: raw_message }
    Result.new(message: "I drafted a #{kind} for #{money(amount)} in #{category.name}. Review it before I save anything.", draft: draft)
  end

  def inferred_category(kind)
    named = user.categories.detect { |category| message.include?(category.name.downcase) }
    return named if named

    preferred = kind == "income" ? /salary|income|pay/ : /food|dining|grocer|restaurant/
    user.categories.find { |category| category.name.match?(preferred) } || user.categories.order(:name).first
  end

  def inferred_description(amount_text, kind)
    text = raw_message.sub(amount_text, "").sub(/\b(spent|paid|bought|purchased|earned|received|got paid)\b/i, "").gsub(/\b(on|for|today|yesterday)\b/i, "").squish
    text.present? ? text.first(100) : (kind == "income" ? "Income" : "Expense")
  end

  def requested_month
    message.match?(/last month|previous month/) ? today - 1.month : today
  end

  def help
    Result.new(message: "I can summarize this month, check budgets, compare spending, find your largest expense, or draft a transaction such as ‘Spent $24 on Food today.’")
  end

  def money(amount)
    ActiveSupport::NumberHelper.number_to_currency(amount)
  end
end
