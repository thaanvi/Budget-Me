class DashboardController < ApplicationController
  before_action :require_authentication

  def show
    @month = selected_month
    @transactions = Current.user.transactions.includes(:category).in_month(@month)
    @income = @transactions.income.sum(:amount)
    @expenses = @transactions.expense.sum(:amount)
    @balance = @income - @expenses
    @recent_transactions = @transactions.newest_first.limit(6)
    @budgets = Current.user.budgets.includes(:category).where(month: @month.beginning_of_month).order("categories.name")
    @spending_by_category = @transactions.expense.joins(:category).group("categories.name", "categories.color").sum(:amount)
  end

  private

  def selected_month
    Date.strptime(params[:month], "%Y-%m")
  rescue Date::Error, TypeError
    Date.current.beginning_of_month
  end
end
