require "test_helper"


class UserTest < ActiveSupport::TestCase
  test "saves with a valid username and password" do
    user = User.new(username: "newuser", password: "pass1234")

    assert user.valid?, "expected user to be valid, got: #{user.errors.full_messages}"
  end

  test "requires a username" do
    user = User.new(password: "pass1234")   # no username

    assert_not user.valid?

    assert_includes user.errors[:username], "can't be blank"
  end

  test "requires username to be unique" do
    user = User.new(username: "Mishary", password: "pass1234")

    assert_not user.valid?
    assert_includes user.errors[:username], "has already been taken"
  end

  test "requires a password" do
    user = User.new(username: "Mishary")   # no password at all

    assert_not user.valid?
    assert_includes user.errors[:password], "can't be blank"
  end

  test "requires password to be at least 8 characters" do
    user = User.new(username: "dave", password: "short")

    assert_not user.valid?
    assert_includes user.errors[:password], "is too short (minimum is 8 characters)"
    end



  test "as_json only exposes id and username" do
    user = users(:one) # fixture named 'one' from test/fixtures/users.yml
    keys = user.as_json.keys.sort

    assert_equal %w[id username], keys
  end
end
