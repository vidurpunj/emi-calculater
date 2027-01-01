module ApplicationHelper
  def contact_email = Rails.configuration.x.contact_email.presence

  def nav_link(name, path)
    link_to name, path, aria: { current: ("page" if current_page?(path)) }
  end
end
