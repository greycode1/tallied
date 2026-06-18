class ReportsController < ApplicationController
  def profit_and_loss
    authorize :report, :profit_and_loss?

    @from = parse_date(params[:from], Date.current.beginning_of_month)
    @to = parse_date(params[:to], Date.current.end_of_month)

    transactions = current_organization.transactions.in_period(@from, @to).includes(:category)

    @income_by_category = transactions.income.group_by(&:category).transform_values { |txns| txns.sum(&:amount_cents) }
    @expense_by_category = transactions.expense.group_by(&:category).transform_values { |txns| txns.sum(&:amount_cents) }
    @total_income = @income_by_category.values.sum
    @total_expenses = @expense_by_category.values.sum
    @net_profit = @total_income - @total_expenses
  end

  private

  def parse_date(value, default)
    value.present? ? Date.parse(value) : default
  rescue ArgumentError
    default
  end
end
