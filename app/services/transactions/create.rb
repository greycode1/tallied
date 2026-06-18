module Transactions
  class Create
    def self.call(organization:, params:, created_by:)
      new(organization:, params:, created_by:).call
    end

    def initialize(organization:, params:, created_by:)
      @organization = organization
      @params = params
      @created_by = created_by
    end

    def call
      transaction = organization.transactions.build(params.merge(created_by: created_by))

      ActiveRecord::Base.transaction do
        unless transaction.save
          raise ActiveRecord::Rollback
        end

        apply_balance_changes!(transaction)
      end

      transaction
    end

    private

    attr_reader :organization, :params, :created_by

    def apply_balance_changes!(transaction)
      case transaction.transaction_type
      when "income"
        transaction.account.increment!(:balance_cents, transaction.amount_cents)
      when "expense"
        transaction.account.decrement!(:balance_cents, transaction.amount_cents)
      when "transfer"
        transaction.account.decrement!(:balance_cents, transaction.amount_cents)
        transaction.transfer_account.increment!(:balance_cents, transaction.amount_cents)
      end
    end
  end
end
