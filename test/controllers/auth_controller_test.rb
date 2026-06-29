require "test_helper"


class AuthControllerTest < ActionDispatch::IntegrationTest
  setup do
    @mishary = users(:mishary)
  end

  test "returns a JWT token with valid credentials" do
    post api_v1_auth_login_path,
         params: { user: { username: "Mishary", password: "password123" } }

    assert_response :ok

    body = response.parsed_body
    assert body.key?("token"), "response JSON should include a 'token' key"
  end

  # ----------------------------------------------------------
  # Wrong credentials
  # ----------------------------------------------------------

  test "rejects a wrong password with 401" do
    post api_v1_auth_login_path,
         params: { user: { username: "mishary", password: "wrongpassword" } }

    assert_response :unauthorized
    assert_equal "Invalid username or password", response.parsed_body["error"]
  end

  test "rejects a non-existent user with 401" do
    post api_v1_auth_login_path,
         params: { user: { username: "nobody", password: "password123" } }

    assert_response :unauthorized
  end

  # ----------------------------------------------------------
  # Malformed requests
  # ----------------------------------------------------------

  test "returns 400 when the 'user' param wrapper is missing" do
    post api_v1_auth_login_path, params: {}

    assert_response :bad_request
    assert_match "Missing required parameter", response.parsed_body["error"]
  end

  test "returns 401 when username is missing inside the user wrapper" do
    post api_v1_auth_login_path, params: { user: { password: "password123" } }

    assert_response :unauthorized
    assert_equal "Invalid username or password", response.parsed_body["error"]
  end

  test "returns 401 when password is missing inside the user wrapper" do
    post api_v1_auth_login_path, params: { user: { username: "mishary" } }

    assert_response :unauthorized
    assert_equal "Invalid username or password", response.parsed_body["error"]
  end
end
