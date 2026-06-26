require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "normalizes email addresses" do
    user = User.new(name: "Taylor", email_address: "  TAYLOR@Example.COM ", password: "password123")
    user.validate
    assert_equal "taylor@example.com", user.email_address
  end

  test "requires a secure password" do
    user = User.new(name: "Taylor", email_address: "taylor@example.com", password: "short")
    assert_not user.valid?
    assert user.errors[:password].any?
  end
end
