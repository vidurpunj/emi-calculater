class Admin::ContactQuestionsController < Admin::BaseController
  def index
    @total = ContactQuestion.count
    @last_page = [ @total.fdiv(ContactQuestion::PER_PAGE).ceil, 1 ].max
    @page = params[:page].to_s.to_i.clamp(1, @last_page)
    @questions = ContactQuestion.newest_first.limit(ContactQuestion::PER_PAGE).offset((@page - 1) * ContactQuestion::PER_PAGE)
  end
end
