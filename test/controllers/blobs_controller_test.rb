require "test_helper"

class BlobsControllerTest < ActionDispatch::IntegrationTest
  # Expected response shape for both create and show:
  #   { "id" => "...", "data" => "<base64>", "size" => "<bytes as string>", "created_at" => "<iso8601>" }
  #
  # Note: "size" is the API name for the DB column "byte_size".
  # Note: "size" is a string, not an integer — matches the spec above.

  RESPONSE_KEYS = %w[id data size created_at].freeze

  setup do
    @mishary   = users(:mishary)
    @headers = auth_headers_for(@mishary)
    @payload = Base64.strict_encode64("hello world")
  end

  # ----------------------------------------------------------
  # Auth guard
  # ----------------------------------------------------------

  test "POST /blobs requires authentication" do
    post api_v1_blobs_path, params: { id: "unauth-1", data: @payload }
    assert_response :unauthorized
  end

  test "GET /blobs/:id requires authentication" do
    get "/api/v1/blobs/dummy-id"
    assert_response :unauthorized
  end

  # ----------------------------------------------------------
  # CREATE — full shape assertion
  # ----------------------------------------------------------

  test "creates a blob and returns the correct response shape" do
    post api_v1_blobs_path,
         params:  { id: "shape-test", data: @payload },
         headers: @headers

    assert_response :created
    body = response.parsed_body

    # Assert every key present, no extras (sort both sides so order doesn't matter)
    assert_equal RESPONSE_KEYS.sort, body.keys.sort

    assert_equal "shape-test",                   body["id"]
    assert_equal @payload,                       body["data"]
    assert_equal "hello world".bytesize.to_s,    body["size"]   # "11", not 11
    assert_match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z/, body["created_at"])
  end

  test "returns 409 conflict for a duplicate blob id" do
    post api_v1_blobs_path, params: { id: "dup-1", data: @payload }, headers: @headers
    assert_response :created

    post api_v1_blobs_path, params: { id: "dup-1", data: @payload }, headers: @headers
    assert_response :conflict
    assert_equal "id already exists", response.parsed_body["error"]
  end

  test "returns 422 for data that is not valid base64" do
    post api_v1_blobs_path,
         params:  { id: "bad-b64", data: "this is not base64!!!" },
         headers: @headers

    assert_response :unprocessable_entity
    assert_match "not valid base64", response.parsed_body["error"]
  end

  test "returns 400 when required fields are missing" do
    post api_v1_blobs_path, params: { id: "no-data" }, headers: @headers
    assert_response :bad_request
    assert_match "data", response.parsed_body["error"]
  end

  # ----------------------------------------------------------
  # SHOW — full shape assertion
  # ----------------------------------------------------------

  test "retrieves a blob with the correct response shape" do
    post api_v1_blobs_path,
         params:  { id: "fetch-me", data: @payload },
         headers: @headers
    assert_response :created

    get "/api/v1/blobs/fetch-me", headers: @headers

    assert_response :ok
    body = response.parsed_body

    # Same shape contract as create
    assert_equal RESPONSE_KEYS.sort, body.keys.sort

    assert_equal "fetch-me",                     body["id"]
    assert_equal @payload,                       body["data"]
    assert_equal "hello world".bytesize.to_s,    body["size"]
    assert_match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z/, body["created_at"])
  end

  test "returns 404 for a blob that does not exist" do
    get "/api/v1/blobs/does-not-exist", headers: @headers
    assert_response :not_found
    assert_match "not found", response.parsed_body["error"].downcase
  end
end
