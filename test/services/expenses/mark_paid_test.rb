require "test_helper"

class Expenses::MarkPaidTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(name: "Tester", email: "exp@test.com", password: "password123", password_confirmation: "password123")
    @org = Organization.create!(name: "Exp Co")
    Membership.create!(user: @user, organization: @org, role: :owner)
    @account = @org.accounts.create!(name: "Checking", account_type: :bank, balance_cents: 1_000_00)
    @category = @org.categories.create!(name: "Software", category_type: :expense)
    @expense = @org.expenses.create!(
      category: @category,
      account: @account,
      created_by: @user,
      approved_by: @user,
      status: :approved,
      amount_cents: 99_00,
      description: "Hosting",
      expense_date: Date.current
    )
  end

  test "marks expense paid and records transaction" do
    Expenses::MarkPaid.call(expense: @expense, created_by: @user)

    assert @expense.reload.paid?
    assert_equal 901_00, @account.reload.balance_cents
    assert @expense.payment_transaction.present?
  end
end
