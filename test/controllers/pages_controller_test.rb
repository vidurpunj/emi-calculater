require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @original_email = Rails.configuration.x.contact_email
    Rails.configuration.x.contact_email = nil
  end

  teardown { Rails.configuration.x.contact_email = @original_email }

  PAGES = {
    "/about" => "About Us",
    "/contact" => "Contact Us",
    "/privacy" => "Privacy Policy",
    "/terms" => "Terms and Conditions"
  }.freeze

  PAGES.each do |path, title|
    test "shows #{title}, marked as current in the footer" do
      get path

      assert_response :success
      assert_select "h1", title
      assert_select "title", /#{title}/
      assert_select ".site-footer a[aria-current=page]", title
    end
  end

  test "every page is linked from the calculator" do
    get root_url

    PAGES.each { |path, title| assert_select ".site-footer a[href='#{path}']", title }
    assert_select ".site-header a[aria-current=page]", "Calculator"
  end

  test "contact and privacy pages show the email address only once it is configured" do
    %w[/contact /privacy].each do |path|
      get path
      assert_select "a[href^=mailto]", false
    end

    Rails.configuration.x.contact_email = "hello@example.com"

    %w[/contact /privacy].each do |path|
      get path
      assert_select "a[href='mailto:hello@example.com']"
    end
  end
end
