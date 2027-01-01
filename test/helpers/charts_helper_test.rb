require "test_helper"

class ChartsHelperTest < ActionView::TestCase
  test "axis ticks are round and cover the maximum" do
    assert_equal [ 0, 100_000, 200_000, 300_000 ], axis_ticks(260_347)
    assert_equal [ 0, 10, 20, 30 ], axis_ticks(25)
    assert_equal 400, axis_ticks(400).last
  end

  test "compacts rupees into lakh and crore" do
    assert_equal "₹2.5 L", compact_rupees(250_000.0)
    assert_equal "₹1 Cr", compact_rupees(10_000_000.0)
    assert_equal "₹50,000", compact_rupees(50_000.0)
  end

  test "pie slices use the large arc past half" do
    assert_equal "M0 0 L0.0 -100.0 A100 100 0 1 1 -100.0 0.0 Z", pie_slice_path(0, 75).sub("-0.0 Z", "0.0 Z")
  end
end
