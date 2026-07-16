class AssistantTransactionsController < ApplicationController
  before_action :require_authentication

  def create
    transaction = Current.user.transactions.new(transaction_params)
    transaction.category = Current.user.categories.find(transaction_params[:category_id])

    Transaction.transaction do
      transaction.save!
      Current.user.assistant_actions.create!(recorded_transaction: transaction, action_type: "create_transaction", source_message: params[:source_message].to_s.first(500))
    end

    render json: { message: "Saved #{transaction.description} for #{helpers.number_to_currency(transaction.amount)}." }, status: :created
  rescue ActiveRecord::RecordInvalid => error
    render json: { message: error.record.errors.full_messages.to_sentence }, status: :unprocessable_entity
  end

  private

  def transaction_params
    params.expect(transaction: [ :description, :amount, :kind, :occurred_on, :category_id ])
  end
end
