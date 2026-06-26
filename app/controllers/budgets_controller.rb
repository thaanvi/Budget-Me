class BudgetsController < ApplicationController
  before_action :require_authentication
  before_action :set_budget, only: [ :edit, :update, :destroy ]
  before_action :set_categories, only: [ :new, :create, :edit, :update ]

  def index
    @month = selected_month
    @budgets = Current.user.budgets.includes(:category).where(month: @month.beginning_of_month).order("categories.name")
  end

  def new
    @budget = Current.user.budgets.new(month: selected_month.beginning_of_month)
  end

  def create
    @budget = Current.user.budgets.new(budget_params)
    if @budget.save
      redirect_to budgets_path(month: @budget.month.strftime("%Y-%m")), notice: "Budget created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @budget.update(budget_params)
      redirect_to budgets_path(month: @budget.month.strftime("%Y-%m")), notice: "Budget updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    month = @budget.month.strftime("%Y-%m")
    @budget.destroy!
    redirect_to budgets_path(month: month), notice: "Budget deleted."
  end

  private

  def set_budget
    @budget = Current.user.budgets.find(params[:id])
  end

  def set_categories
    @categories = Current.user.categories.order(:name)
  end

  def budget_params
    params.expect(budget: [ :category_id, :amount, :month ])
  end

  def selected_month
    Date.strptime(params[:month], "%Y-%m")
  rescue Date::Error, TypeError
    Date.current.beginning_of_month
  end
end
