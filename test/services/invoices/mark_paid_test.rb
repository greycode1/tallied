require "test_helper"

class Invoices::MarkPaidTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(name: "Tester", email: "inv@test.com", password: "password123", password_confirmation: "password123")
    @org = Organization.create!(name: "Inv Co")
    Membership.create!(user: @user, organization: @org, role: :owner)
    @account = @org.accounts.create!(name: "Checking", account_type: :bank, balance_cents: 0)
    @customer = @org.contacts.create!(name: "Client", contact_type: :customer)
    @invoice = @org.invoices.build(contact: @customer, created_by: @user, issue_date: Date.current, due_on: 30.days.from_now, status: :sent, tax_rate: 0)
    @invoice.line_items.build(description: "Work", quantity: 1, unit_price_cents: 500_00)
    @invoice.save!
  end

  test "marks invoice paid and records income" do
    Invoices::MarkPaid.call(invoice: @invoice, account: @account, created_by: @user)

    assert @invoice.reload.paid?
    assert_equal 500_00, @account.reload.balance_cents
    assert @invoice.payment_transaction.present?
  end
end
