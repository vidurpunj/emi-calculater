module CalculatorsHelper
  # Indian digit grouping: 12,34,567
  LAKH_GROUPING = /(\d+?)(?=(\d\d)+(\d)(?!\d))/

  LOAN_PRESETS = {
    "Home loan" => { amount: 5_000_000, rate: 8.5, tenure: 20, unit: "years" },
    "Car loan" => { amount: 800_000, rate: 9.5, tenure: 5, unit: "years" },
    "Personal loan" => { amount: 300_000, rate: 12, tenure: 3, unit: "years" }
  }.freeze

  def rupees(value)
    number_to_currency(value, unit: "₹", precision: 0, delimiter_pattern: LAKH_GROUPING)
  end

  # Plain value for a number input: 8.5 and 20, not 20.0
  def input_number(value)
    number_with_precision(value, precision: 2, strip_insignificant_zeros: true)
  end

  def tenure_in_words(months)
    years, rest = months.divmod(12)
    [ (pluralize(years, "year") if years.positive?), (pluralize(rest, "month") if rest.positive?) ].compact.join(" ")
  end
end
