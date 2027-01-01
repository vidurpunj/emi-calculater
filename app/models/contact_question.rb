# A message sent through the Contact Us form.
class ContactQuestion < ApplicationRecord
  PER_PAGE = 25

  normalizes :full_name, :email, :message, with: ->(value) { value.strip }

  validates :full_name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, length: { maximum: 254 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, message: "must look like name@example.com" }, allow_blank: true
  validates :message, presence: true, length: { maximum: 5_000 }

  scope :newest_first, -> { order(id: :desc) }

  def self.human_attribute_name(attribute, options = {})
    attribute.to_s == "message" ? "Your question" : super
  end
end
