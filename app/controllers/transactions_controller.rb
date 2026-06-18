class TransactionsController < ApplicationController
  before_action :set_transaction, only: [ :show ]

  def index
    @transactions = policy_scope(Transaction).recent.includes(:account, :category, :contact)
    authorize Transaction
  end

  def show
  end

  def new
    @transaction = current_organization.transactions.build(occurred_on: Date.current)
    authorize @transaction
    load_form_data
  end

  def create
    authorize Transaction.new(organization: current_organization)

    @transaction = Transactions::Create.call(
      organization: current_organization,
      created_by: current_user,
      params: transaction_params
    )

    if @transaction.persisted?
      redirect_to transactions_path, notice: "Transaction recorded."
    else
      load_form_data
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_transaction
    @transaction = policy_scope(Transaction).find(params[:id])
    authorize @transaction
  end

  def load_form_data
    @accounts = current_organization.accounts.active_accounts.ordered
    @categories = current_organization.categories.ordered
    @contacts = current_organization.contacts.ordered
  end

  def transaction_params
    params.require(:transaction).permit(
      :account_id, :category_id, :contact_id, :transfer_account_id,
      :transaction_type, :amount, :description, :occurred_on
    )
  end
end
