class SessionsController < ApplicationController
  def new
    redirect_to root_path if authenticated?
  end

  def create
    user = User.authenticate_by(email_address: params[:email_address], password: params[:password])

    if user
      start_new_session_for(user)
      redirect_to redirect_after_authentication, notice: "Welcome back, #{user.name}!"
    else
      flash.now[:alert] = "That email or password was not recognized."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    terminate_session
    redirect_to new_session_path, notice: "You have been signed out."
  end
end
