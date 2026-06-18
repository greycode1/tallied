module Invoices
  class MarkPaid
    def self.call(invoice:, account:, created_by:)
      new(invoice:, account:, created_by:).call
    end

    def initialize(invoice:, account:, created_by:)
      @invoice = invoice
      @account = account
      @created_by = created_by
    end

    def call
      raise StandardError, "Invoice already paid" if invoice.paid?

      income_category = invoice.organization.categories.income.find_or_create_by!(name: "Sales Income") do |category|
        category.category_type = :income
      end

      ActiveRecord::Base.transaction do
        transaction = Transactions::Create.call(
          organization: invoice.organization,
          created_by: created_by,
          params: {
            account: account,
            category: income_category,
            contact: invoice.contact,
            transaction_type: :income,
            amount_cents: invoice.total_cents,
            description: "Payment for #{invoice.number}",
            occurred_on: Date.current
          }
        )

        invoice.update!(status: :paid, payment_transaction: transaction)
      end

      invoice
    end

    private

    attr_reader :invoice, :account, :created_by
  end
end
