class InvoicesController < ApplicationController
  before_action :set_invoice, only: [ :show, :edit, :update, :mark_paid ]

  def index
    @invoices = policy_scope(Invoice).recent.includes(:contact)
    authorize Invoice
  end

  def show
  end

  def new
    @invoice = current_organization.invoices.build(issue_date: Date.current, due_on: 30.days.from_now.to_date)
    @invoice.line_items.build
    authorize @invoice
    @customers = current_organization.contacts.customers.ordered
  end

  def create
    @invoice = current_organization.invoices.build(invoice_params)
    @invoice.created_by = current_user
    authorize @invoice

    if @invoice.save
      redirect_to @invoice, notice: "Invoice created."
    else
      @customers = current_organization.contacts.customers.ordered
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @customers = current_organization.contacts.customers.ordered
  end

  def update
    if @invoice.update(invoice_params)
      redirect_to @invoice, notice: "Invoice updated."
    else
      @customers = current_organization.contacts.customers.ordered
      render :edit, status: :unprocessable_entity
    end
  end

  def mark_paid
    authorize @invoice, :mark_paid?
    account = current_organization.accounts.active_accounts.find(params[:account_id])
    Invoices::MarkPaid.call(invoice: @invoice, account: account, created_by: current_user)
    redirect_to @invoice, notice: "Invoice marked as paid."
  rescue StandardError => e
    redirect_to @invoice, alert: e.message
  end

  private

  def set_invoice
    @invoice = policy_scope(Invoice).find(params[:id])
    authorize @invoice
  end

  def invoice_params
    params.require(:invoice).permit(
      :contact_id, :status, :issue_date, :due_on, :tax_rate, :notes,
      line_items_attributes: [ :id, :description, :quantity, :unit_price, :_destroy ]
    )
  end
end
