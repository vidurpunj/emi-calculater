require "test_helper"

class LoanTest < ActiveSupport::TestCase
  test "calculates a known EMI" do
    loan = Loan.new(amount: 1_000_000, rate: 12, tenure: 12, unit: "months")

    assert_equal BigDecimal("88848.79"), loan.emi.round(2)
    assert_equal BigDecimal("66185.46"), loan.total_interest.round(2)
  end

  test "splits an interest-free loan evenly" do
    loan = Loan.new(amount: 120_000, rate: 0, tenure: 1, unit: "years")

    assert_equal 10_000, loan.emi
    assert_equal 0, loan.total_interest
    assert_equal 100, loan.principal_share
  end

  test "schedule repays the loan exactly, even at the limits" do
    [ [ 2_500_000, 8.5, 240 ], [ 1_000, 50, 480 ], [ 1_000_000_000, 50, 480 ], [ 1_000, 0.01, 480 ], [ 5_000, 10, 1 ] ].each do |amount, rate, tenure|
      loan = Loan.new(amount:, rate:, tenure:, unit: "months")

      assert_equal tenure, loan.schedule.size
      assert_in_delta amount, loan.schedule.sum(&:principal), 0.0001
      assert_in_delta loan.total_interest, loan.schedule.sum(&:interest), 0.0001
      assert_equal 0, loan.schedule.last.balance
    end
  end

  test "groups instalments into loan years" do
    years = Loan.new(amount: 100_000, rate: 10, tenure: 2.5, unit: "years").years

    assert_equal [ 12, 12, 6 ], years.map { |year| year.installments.size }
  end

  test "rejects values outside the limits" do
    { amount: [ nil, "", "abc", 999, 1_000_000_001 ], rate: [ nil, "", -1, 51 ], tenure: [ nil, "", 0, 41 ], unit: [ nil, "days" ] }.each do |name, values|
      values.each do |value|
        loan = Loan.new(name => value)
        assert_not loan.valid?, "#{name}=#{value.inspect} should be invalid"
        assert loan.errors.include?(name)
      end
    end
  end

  test "rejects part months" do
    assert_not Loan.new(tenure: 6.5, unit: "months").valid?
  end
end
