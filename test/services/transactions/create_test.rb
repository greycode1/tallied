require "test_helper"

class Transactions::CreateTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(name: "Tester", email: "txn@test.com", password: "password123", password_confirmation: "password123")
    @org = Organization.create!(name: "Txn Co")
    Membership.create!(user: @user, organization: @org, role: :owner)
    @account = @org.accounts.create!(name: "Checking", account_type: :bank, balance_cents: 1_000_00)
    @category = @org.categories.create!(name: "Sales", category_type: :income)
  end

  test "records income and updates balance" do
    transaction = Transactions::Create.call(
      organization: @org,
      created_by: @user,
      params: {
        account_id: @account.id,
        category_id: @category.id,
        transaction_type: :income,
        amount_cents: 250_00,
        description: "Consulting",
        occurred_on: Date.current
      }
    )

    assert transaction.persisted?
    assert_equal 1_250_00, @account.reload.balance_cents
  end

  test "records transfer between accounts" do
    savings = @org.accounts.create!(name: "Savings", account_type: :bank, balance_cents: 0)

    Transactions::Create.call(
      organization: @org,
      created_by: @user,
      params: {
        account_id: @account.id,
        transfer_account_id: savings.id,
        transaction_type: :transfer,
        amount_cents: 100_00,
        description: "Transfer to savings",
        occurred_on: Date.current
      }
    )

    assert_equal 900_00, @account.reload.balance_cents
    assert_equal 100_00, savings.reload.balance_cents
  end
end
