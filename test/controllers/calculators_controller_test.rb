require "test_helper"

class CalculatorsControllerTest < ActionDispatch::IntegrationTest
  test "shows a default calculation" do
    get root_url

    assert_response :success
    assert_select ".emi", "₹21,696"
    assert_select "tr.year", 20
  end

  test "charts the split and each year's payments" do
    get root_url

    assert_select ".pie path", 2
    assert_select ".bar", 20
  end

  test "charts months for a loan of a year or less, and a whole pie without interest" do
    get root_url(amount: 120_000, rate: 0, tenure: 6, unit: "months")

    assert_response :success
    assert_select ".pie circle", 1
    assert_select ".bar", 6
    assert_select ".stack .interest", false
  end

  test "calculates from the query string with Indian digit grouping" do
    get root_url(amount: 1_000_000, rate: 12, tenure: 12, unit: "months")

    assert_response :success
    assert_select ".emi", "₹88,849"
    assert_select ".totals dd", /₹10,66,185/
    assert_select "input[name=amount][value='1000000']"
  end

  test "explains invalid input instead of showing a result" do
    get root_url(amount: "", rate: 99, tenure: 0, unit: "years")

    assert_response :unprocessable_content
    assert_select ".errors li", 3
    assert_select ".emi", false
  end

  test "leaves validation to the server so bad input never keeps a stale result" do
    get root_url

    assert_select "form[novalidate]"
  end

  test "ignores malformed parameters" do
    get root_url(amount: [ "1" ], rate: { a: 1 })

    assert_response :success
  end
end
