class ContactQuestionsController < ApplicationController
  rate_limit to: 10, within: 1.hour, only: :create, with: :reject_too_many

  def new
    @question = ContactQuestion.new
  end

  def create
    @question = ContactQuestion.new(question_params)

    if @question.save
      redirect_to contact_path, notice: "Thank you! We've received your question."
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def question_params
    params.expect(contact_question: [ :full_name, :email, :message ])
  end

  # Re-renders the form so the visitor doesn't lose what they typed.
  def reject_too_many
    @question = ContactQuestion.new(question_params)
    flash.now[:alert] = "You've sent several messages recently. Please try again in an hour."
    render :new, status: :too_many_requests
  end
end
