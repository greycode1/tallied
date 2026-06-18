module Expenses
  class Approve
    def self.call(expense:, approved_by:)
      new(expense:, approved_by:).call
    end

    def initialize(expense:, approved_by:)
      @expense = expense
      @approved_by = approved_by
    end

    def call
      expense.update!(status: :approved, approved_by: approved_by)
      expense
    end

    private

    attr_reader :expense, :approved_by
  end
end
