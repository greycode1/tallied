class AccountsController < ApplicationController
  before_action :set_account, only: [ :show, :edit, :update ]

  def index
    @accounts = policy_scope(Account).active_accounts.ordered
    authorize Account
  end

  def show
    @transactions = @account.transactions.recent.limit(20)
  end

  def new
    @account = current_organization.accounts.build
    authorize @account
  end

  def create
    @account = current_organization.accounts.build(account_params)
    authorize @account

    if @account.save
      redirect_to @account, notice: "Account created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @account.update(account_params)
      redirect_to @account, notice: "Account updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_account
    @account = policy_scope(Account).find(params[:id])
    authorize @account
  end

  def account_params
    params.require(:account).permit(:name, :account_type, :opening_balance, :currency, :active)
  end
end
