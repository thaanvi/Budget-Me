class AssistantsController < ApplicationController
  before_action :require_authentication

  def create
    result = BudgetAssistant.new(user: Current.user).reply(params[:message])
    render json: { message: result.message, draft: result.draft }
  end
end
