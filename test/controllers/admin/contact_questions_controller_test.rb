require "test_helper"

class Admin::ContactQuestionsControllerTest < ActionDispatch::IntegrationTest
  PATH = "/admin/contact-us/questions"

  setup do
    @original_env = ENV.values_at("ADMIN_USERNAME", "ADMIN_PASSWORD")
    ENV["ADMIN_USERNAME"], ENV["ADMIN_PASSWORD"] = "admin", "correct-password"
  end

  teardown { ENV["ADMIN_USERNAME"], ENV["ADMIN_PASSWORD"] = @original_env }

  test "asks for a login and rejects a wrong one" do
    get PATH
    assert_response :unauthorized

    get PATH, headers: login("admin", "wrong")
    assert_response :unauthorized
  end

  test "stays closed when no login is configured" do
    ENV["ADMIN_PASSWORD"] = ""
    get PATH, headers: login("admin", "")

    assert_response :forbidden
  end

  test "lists questions newest first with their text escaped" do
    create_question("First")
    create_question("<script>alert(1)</script>")
    get PATH, headers: login

    assert_response :success
    assert_equal "no-store", response.headers["cache-control"]
    assert_equal [ "<script>alert(1)</script>", "First" ], css_select(".message").map(&:text)
    assert_select ".message script", false
  end

  test "splits long lists into pages" do
    26.times { |i| create_question("Question #{i}") }

    get PATH, headers: login
    assert_select ".message", 25
    assert_select "a[rel=next]"

    get PATH, params: { page: 99 }, headers: login
    assert_select ".message", 1
    assert_select "a[rel=next]", false
  end

  test "shows an empty state" do
    get PATH, headers: login

    assert_select "p", /No questions yet/
  end

  private

  def login(username = "admin", password = "correct-password")
    { "Authorization" => ActionController::HttpAuthentication::Basic.encode_credentials(username, password) }
  end

  def create_question(message)
    ContactQuestion.create!(full_name: "Asha Rao", email: "asha@example.com", message:)
  end
end
