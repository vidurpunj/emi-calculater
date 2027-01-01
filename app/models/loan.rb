# A reducing-balance loan. Not persisted: it validates the calculator's inputs
# and derives the EMI and the amortization schedule from them.
class Loan
  include ActiveModel::Model
  include ActiveModel::Attributes

  AMOUNT_RANGE = 1_000..1_000_000_000
  RATE_RANGE = 0..50
  MAX_MONTHS = 480
  UNITS = %w[years months].freeze

  # Significant digits kept in division and powers. Balances are never rounded
  # to paise along the way, so the last instalment closes the loan exactly.
  PRECISION = 50

  Installment = Data.define(:number, :principal, :interest, :balance) do
    def payment = principal + interest
  end
  Year = Data.define(:number, :installments) do
    def principal = installments.sum(&:principal)
    def interest = installments.sum(&:interest)
    def payment = principal + interest
    def balance = installments.last.balance
  end

  attribute :amount, :decimal, default: 2_500_000
  attribute :rate, :decimal, default: 8.5
  attribute :tenure, :decimal, default: 20
  attribute :unit, :string, default: "years"

  validates :amount, numericality: { in: AMOUNT_RANGE, message: "must be between ₹1,000 and ₹100 crore" }
  validates :rate, numericality: { in: RATE_RANGE, message: "must be between 0% and 50%" }
  validates :unit, inclusion: { in: UNITS, message: "must be years or months" }
  validate :tenure_within_limits

  def self.human_attribute_name(attribute, options = {})
    { "amount" => "Loan amount", "rate" => "Interest rate", "tenure" => "Loan tenure" }.fetch(attribute.to_s) { super }
  end

  def months
    (unit == "years" ? tenure * 12 : tenure).round
  end

  # EMI = P * r * (1 + r)^n / ((1 + r)^n - 1), or P / n when there is no interest.
  def emi
    @emi ||= if monthly_rate.zero?
      amount.div(months, PRECISION)
    else
      growth = (1 + monthly_rate).power(months, PRECISION)
      (amount * monthly_rate * growth).div(growth - 1, PRECISION)
    end
  end

  def total_payment = emi * months
  def total_interest = total_payment - amount
  def principal_share = (amount / total_payment * 100).round(1)
  def interest_share = 100 - principal_share

  def schedule
    @schedule ||= begin
      balance = amount
      (1..months).map do |number|
        interest = (balance * monthly_rate).round(30)
        principal = emi - interest
        balance = number == months ? BigDecimal(0) : balance - principal
        Installment.new(number:, principal:, interest:, balance:)
      end
    end
  end

  # Loan years (months 1-12, 13-24, ...), not calendar years.
  def years
    schedule.each_slice(12).with_index(1).map { |installments, number| Year.new(number:, installments:) }
  end

  private

  def monthly_rate
    @monthly_rate ||= rate.div(1200, PRECISION)
  end

  def tenure_within_limits
    if tenure.nil? || !months.between?(1, MAX_MONTHS)
      errors.add(:tenure, "must be between 1 month and 40 years")
    elsif unit == "months" && tenure != months
      errors.add(:tenure, "must be a whole number of months")
    end
  end
end
