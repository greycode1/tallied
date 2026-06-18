require "application_system_test_case"

class AppFlowsTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(
      name: "Flow Tester",
      email: "flows@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    @org = Organization.create!(name: "Flow Co")
    Membership.create!(user: @user, organization: @org, role: :owner)
    @org.categories.create!(name: "Sales", category_type: :income)
    @org.categories.create!(name: "Software", category_type: :expense)
    @org.accounts.create!(name: "Checking", account_type: :bank, balance_cents: 0)
    @customer = @org.contacts.create!(name: "Client A", contact_type: :customer, email: "a@client.com")
    @vendor = @org.contacts.create!(name: "Vendor B", contact_type: :vendor)
    sign_in_as(@user)
  end

  test "create account" do
    visit new_account_path
    fill_in "Name", with: "Savings"
    select "Bank", from: "Account type"
    fill_in "Opening balance (USD)", with: "1000"
    click_button "Create Account"
    assert_text "Account created"
    assert_text "$1,000.00"
  end

  test "record income transaction" do
    visit new_transaction_path
    select "Income", from: "Transaction type"
    select "Checking", from: "Account"
    fill_in "Amount (USD)", with: "250"
    fill_in "Description", with: "Consulting fee"
    fill_in "Occurred on", with: Date.current.to_s
    click_button "Save transaction"
    assert_text "Transaction recorded"
    assert_text "Consulting fee"
  end

  test "create customer and invoice" do
    visit new_invoice_path
    select "Client A", from: "Customer"
    fill_in "Issue date", with: Date.current.to_s
    fill_in "Due on", with: 30.days.from_now.to_date.to_s
    fill_in "Description", with: "Monthly retainer"
    fill_in "Quantity", with: "1"
    fill_in "Unit price", with: "500"
    click_button "Create Invoice"
    assert_text "Invoice created"
    assert_text "INV-"
  end

  test "create and approve expense" do
    visit new_expense_path
    fill_in "Description", with: "SaaS subscription"
    fill_in "Amount (USD)", with: "29"
    fill_in "Expense date", with: Date.current.to_s
    select "Software", from: "Category"
    select "Checking", from: "Payment account"
    click_button "Create Expense"
    assert_text "Expense recorded"
    click_button "Approve"
    assert_text "Expense approved"
    click_button "Mark paid"
    assert_text "Expense marked as paid"
  end

  test "profit and loss report" do
    visit profit_and_loss_report_path
    assert_text "Profit & Loss"
    assert_text "Total income"
    assert_text "Total expenses"
  end

  test "mark invoice as paid" do
    invoice = @org.invoices.build(
      contact: @customer,
      created_by: @user,
      issue_date: Date.current,
      due_on: 30.days.from_now,
      status: :sent,
      tax_rate: 0
    )
    invoice.line_items.build(description: "Work", quantity: 1, unit_price_cents: 100_00)
    invoice.save!

    visit invoice_path(invoice)
    select "Checking", from: "account_id"
    click_button "Mark as paid"
    assert_text "Invoice marked as paid"
    assert_text "paid"
  end

  test "existing user can sign in" do
    sign_out @user
    visit new_user_session_path
    fill_in "Email", with: "flows@example.com"
    fill_in "Password", with: "password123"
    click_button "Log in"
    assert_text "Dashboard"
    assert_text "Flow Co"
  end
end
