class CalculatorsController < ApplicationController
  def show
    @loan = Loan.new(params.permit(:amount, :rate, :tenure, :unit))
    render :show, status: @loan.valid? ? :ok : :unprocessable_content
  end
end
