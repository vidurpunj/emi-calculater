module ChartsHelper
  PIE_RADIUS = 100

  # SVG path for a pie slice covering from..to percent, clockwise from the top.
  # A full circle can't be drawn as one arc, so draw that case as a <circle>.
  def pie_slice_path(from, to)
    x1, y1 = pie_point(from)
    x2, y2 = pie_point(to)
    large_arc = to - from > 50 ? 1 : 0

    "M0 0 L#{x1} #{y1} A#{PIE_RADIUS} #{PIE_RADIUS} 0 #{large_arc} 1 #{x2} #{y2} Z"
  end

  # Evenly spaced round numbers from 0 up to at least max.
  def axis_ticks(max)
    rough = max.to_f / 4
    magnitude = 10.0**Math.log10(rough).floor
    step = [ 1, 2, 2.5, 5, 10 ].map { |multiple| multiple * magnitude }.find { |candidate| candidate >= rough }

    (0..(max / step).ceil).map { |i| i * step }
  end

  # ₹2.5 L, ₹1 Cr
  def compact_rupees(value)
    divisor, suffix = if value >= 10_000_000 then [ 10_000_000, " Cr" ]
    elsif value >= 100_000 then [ 100_000, " L" ]
    else [ 1, "" ]
    end

    number_to_currency(value / divisor, unit: "₹", precision: 2, strip_insignificant_zeros: true,
      delimiter_pattern: CalculatorsHelper::LAKH_GROUPING) + suffix
  end

  # Label every bar when there's room, otherwise the first and every fifth.
  def label_bar?(number, count)
    count <= 12 || number == 1 || (number % 5).zero?
  end

  private

  def pie_point(percent)
    angle = percent.to_f / 100 * 2 * Math::PI
    [ (PIE_RADIUS * Math.sin(angle)).round(3), (-PIE_RADIUS * Math.cos(angle)).round(3) ]
  end
end
