require "test_helper"

class ContactQuestionTest < ActiveSupport::TestCase
  VALID = { full_name: "Asha Rao", email: "asha@example.com", message: "How is EMI rounded?" }.freeze

  test "trims surrounding whitespace" do
    question = ContactQuestion.create!(VALID.merge(full_name: "  Asha Rao ", email: " asha@example.com "))

    assert_equal [ "Asha Rao", "asha@example.com" ], [ question.full_name, question.email ]
  end

  test "rejects missing, malformed and oversized values" do
    { full_name: [ "", " ", "a" * 101 ], email: [ "", "asha", "a@b c" ], message: [ "", "\n", "a" * 5_001 ] }.each do |name, values|
      values.each do |value|
        question = ContactQuestion.new(VALID.merge(name => value))
        assert_not question.valid?, "#{name}=#{value.inspect[0, 20]} should be invalid"
        assert_equal 1, question.errors[name].size
      end
    end
  end
end
