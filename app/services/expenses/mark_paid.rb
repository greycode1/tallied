module Expenses
  class MarkPaid
    def self.call(expense:, created_by:)
      new(expense:, created_by:).call
    end

    def initialize(expense:, created_by:)
      @expense = expense
      @created_by = created_by
    end

    def call
      raise StandardError, "Expense must be approved before payment" unless expense.approved?

      ActiveRecord::Base.transaction do
        transaction = Transactions::Create.call(
          organization: expense.organization,
          created_by: created_by,
          params: {
            account: expense.account,
            category: expense.category,
            contact: expense.contact,
            transaction_type: :expense,
            amount_cents: expense.amount_cents,
            description: expense.description,
            occurred_on: expense.expense_date
          }
        )

        expense.update!(status: :paid, payment_transaction: transaction)
      end

      expense
    end

    private

    attr_reader :expense, :created_by
  end
end
