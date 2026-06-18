require "application_system_test_case"

class FormErrorsTest < ApplicationSystemTestCase
  include Devise::Test::IntegrationHelpers

  setup do
    @user = User.create!(
      name: "Error Tester",
      email: "errors@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    @org = Organization.create!(name: "Error Co")
    Membership.create!(user: @user, organization: @org, role: :owner)
    @org.categories.create!(name: "Software", category_type: :expense)
    @org.accounts.create!(name: "Checking", account_type: :bank, balance_cents: 0)
    sign_in_as(@user)
  end

  test "account form shows validation errors" do
    visit new_account_path
    click_button "Create Account"

    assert_text(/errors? prevented this from being saved/)
    assert_text "Name can't be blank"
  end

  test "category form shows validation errors" do
    visit new_category_path
    click_button "Create Category"

    assert_text(/errors? prevented this from being saved/)
    assert_text "Name can't be blank"
  end

  test "contact form shows validation errors" do
    visit new_contact_path
    click_button "Create Contact"

    assert_text(/errors? prevented this from being saved/)
    assert_text "Name can't be blank"
  end

  test "transaction form shows validation errors" do
    visit new_transaction_path
    click_button "Save transaction"

    assert_text(/errors? prevented this from being saved/)
    assert_text "Description can't be blank"
    assert_text "Amount can't be blank"
  end

  test "expense form shows validation errors" do
    visit new_expense_path
    click_button "Create Expense"

    assert_text(/errors? prevented this from being saved/)
    assert_text "Description can't be blank"
    assert_text "Amount can't be blank"
  end

  test "invoice form shows validation errors" do
    visit new_invoice_path
    click_button "Create Invoice"

    assert_text(/errors? prevented this from being saved/)
  end

  test "sign in shows invalid credentials message" do
    sign_out @user
    visit new_user_session_path
    fill_in "Email", with: "errors@example.com"
    fill_in "Password", with: "wrong-password"
    click_button "Log in"

    assert_text(/invalid email or password/i)
  end

  test "sign up shows validation errors" do
    sign_out @user
    visit new_user_registration_path
    click_button "Create account"

    assert_text(/errors? prevented this from being saved/)
    assert_text "Email can't be blank"
  end
end
