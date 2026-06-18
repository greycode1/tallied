class ExpensesController < ApplicationController
  before_action :set_expense, only: [ :show, :edit, :update, :approve, :mark_paid ]

  def index
    @expenses = policy_scope(Expense).recent.includes(:category, :contact, :account)
    authorize Expense
  end

  def show
  end

  def new
    @expense = current_organization.expenses.build(expense_date: Date.current)
    authorize @expense
    load_form_data
  end

  def create
    @expense = current_organization.expenses.build(expense_params)
    @expense.created_by = current_user
    authorize @expense

    if @expense.save
      redirect_to @expense, notice: "Expense recorded."
    else
      load_form_data
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    load_form_data
  end

  def update
    if @expense.update(expense_params)
      redirect_to @expense, notice: "Expense updated."
    else
      load_form_data
      render :edit, status: :unprocessable_entity
    end
  end

  def approve
    authorize @expense, :approve?
    Expenses::Approve.call(expense: @expense, approved_by: current_user)
    redirect_to @expense, notice: "Expense approved."
  end

  def mark_paid
    authorize @expense, :mark_paid?
    Expenses::MarkPaid.call(expense: @expense, created_by: current_user)
    redirect_to @expense, notice: "Expense marked as paid."
  rescue StandardError => e
    redirect_to @expense, alert: e.message
  end

  private

  def set_expense
    @expense = policy_scope(Expense).find(params[:id])
    authorize @expense
  end

  def load_form_data
    @accounts = current_organization.accounts.active_accounts.ordered
    @categories = current_organization.categories.expense.ordered
    @vendors = current_organization.contacts.vendors.ordered
  end

  def expense_params
    params.require(:expense).permit(
      :contact_id, :category_id, :account_id, :amount, :description, :expense_date, :receipt
    )
  end
end
