require "test_helper"

class ContactQuestionsControllerTest < ActionDispatch::IntegrationTest
  VALID = { full_name: "Asha Rao", email: "asha@example.com", message: "How is EMI rounded?" }.freeze

  test "stores the question and thanks the visitor" do
    assert_difference -> { ContactQuestion.count } do
      post contact_url, params: { contact_question: VALID }
    end

    assert_equal VALID.stringify_keys, ContactQuestion.newest_first.first.slice(:full_name, :email, :message)
    assert_redirected_to contact_url
    follow_redirect!
    assert_select "[role=status] h2", /Thank you/
    assert_select "form", false

    get contact_url
    assert_select "form.contact-form"
  end

  test "keeps what was typed when something is missing" do
    assert_no_difference -> { ContactQuestion.count } do
      post contact_url, params: { contact_question: VALID.merge(email: "") }
    end

    assert_response :unprocessable_content
    assert_select ".errors li", "Email can't be blank"
    assert_select "textarea", /How is EMI rounded/
  end

  test "rejects a request without form data" do
    post contact_url

    assert_response :bad_request
  end
end
