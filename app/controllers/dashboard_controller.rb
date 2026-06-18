class DashboardController < ApplicationController
  def show
    @cash_on_hand = current_organization.accounts.active_accounts.where(account_type: [ :bank, :cash ]).sum(:balance_cents)
    @outstanding_invoices = current_organization.invoices.outstanding.sum(:total_cents)
    @pending_expenses = current_organization.expenses.pending_approval.sum(:amount_cents)
    @income_this_month = income_this_month
    @expenses_this_month = expenses_this_month
    @recent_transactions = current_organization.transactions.recent.includes(:account, :category).limit(8)
    @recent_invoices = current_organization.invoices.recent.includes(:contact).limit(5)
  end

  private

  def income_this_month
    current_organization.transactions.income.in_period(month_start, month_end).sum(:amount_cents)
  end

  def expenses_this_month
    current_organization.transactions.expense.in_period(month_start, month_end).sum(:amount_cents)
  end

  def month_start
    Date.current.beginning_of_month
  end

  def month_end
    Date.current.end_of_month
  end
end
