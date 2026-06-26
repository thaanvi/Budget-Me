class TransactionsController < ApplicationController
  before_action :require_authentication
  before_action :set_transaction, only: [ :edit, :update, :destroy ]
  before_action :set_categories, only: [ :new, :create, :edit, :update ]

  def index
    @month = selected_month
    @transactions = Current.user.transactions.includes(:category).in_month(@month).newest_first
  end

  def new
    @transaction = Current.user.transactions.new(occurred_on: Date.current, kind: params[:kind] || "expense")
  end

  def create
    @transaction = Current.user.transactions.new(transaction_params)

    if @transaction.save
      redirect_to transactions_path(month: @transaction.occurred_on.strftime("%Y-%m")), notice: "Transaction added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @transaction.update(transaction_params)
      redirect_to transactions_path(month: @transaction.occurred_on.strftime("%Y-%m")), notice: "Transaction updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    month = @transaction.occurred_on.strftime("%Y-%m")
    @transaction.destroy!
    redirect_to transactions_path(month: month), notice: "Transaction deleted."
  end

  private

  def set_transaction
    @transaction = Current.user.transactions.find(params[:id])
  end

  def set_categories
    @categories = Current.user.categories.order(:name)
  end

  def transaction_params
    params.expect(transaction: [ :description, :amount, :kind, :occurred_on, :category_id, :notes ])
  end

  def selected_month
    Date.strptime(params[:month], "%Y-%m")
  rescue Date::Error, TypeError
    Date.current.beginning_of_month
  end
end
