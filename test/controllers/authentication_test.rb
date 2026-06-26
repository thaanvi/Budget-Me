require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  test "guest is redirected to sign in" do
    get root_path
    assert_redirected_to new_session_path
  end

  test "user can sign in and sign out" do
    post session_path, params: { email_address: "alex@example.com", password: "password123" }
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success

    delete session_path
    assert_redirected_to new_session_path
  end
end
