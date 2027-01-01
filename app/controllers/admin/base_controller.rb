# Everything under /admin needs the ADMIN_USERNAME and ADMIN_PASSWORD login.
# If either isn't set, the admin area stays closed.
class Admin::BaseController < ApplicationController
  before_action :require_admin
  before_action :no_store

  private

  def require_admin
    username, password = ENV.values_at("ADMIN_USERNAME", "ADMIN_PASSWORD")

    if username.blank? || password.blank?
      render plain: "Admin login isn't set up. Set ADMIN_USERNAME and ADMIN_PASSWORD, then restart the server.", status: :forbidden
    else
      http_basic_authenticate_or_request_with name: username, password: password, realm: "Admin"
    end
  end
end
