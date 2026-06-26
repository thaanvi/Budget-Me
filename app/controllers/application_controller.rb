class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :resume_session
  helper_method :authenticated?

  private

  def resume_session
    Current.user = User.find_by(id: session[:user_id])
  end

  def require_authentication
    return if authenticated?

    session[:return_to_after_authenticating] = request.fullpath if request.get? || request.head?
    redirect_to new_session_path, alert: "Please sign in to continue."
  end

  def authenticated?
    Current.user.present?
  end

  def start_new_session_for(user)
    return_to = session[:return_to_after_authenticating]
    reset_session
    session[:user_id] = user.id
    session[:return_to_after_authenticating] = return_to if return_to
  end

  def terminate_session
    reset_session
    Current.user = nil
  end

  def redirect_after_authentication
    session.delete(:return_to_after_authenticating) || root_path
  end
end
