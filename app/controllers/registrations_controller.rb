class RegistrationsController < ApplicationController
  def new
    redirect_to root_path if authenticated?
    @user = User.new
  end

  def create
    @user = User.new(registration_params)

    if @user.save
      create_default_categories
      start_new_session_for(@user)
      redirect_to root_path, notice: "Your BudgetMe account is ready."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def registration_params
    params.expect(user: [ :name, :email_address, :password, :password_confirmation ])
  end

  def create_default_categories
    [
      [ "Salary", "#8B6F47" ], [ "Housing", "#6F4E37" ], [ "Food", "#A26745" ],
      [ "Transport", "#9C7A5B" ], [ "Fun", "#B08968" ], [ "Other", "#C2A878" ]
    ].each { |name, color| @user.categories.create!(name: name, color: color) }
  end
end
