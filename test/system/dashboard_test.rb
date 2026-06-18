require "application_system_test_case"

class DashboardTest < ApplicationSystemTestCase
  setup do
    @user = User.create!(
      name: "Dashboard Tester",
      email: "dashboard@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    @organization = Organization.create!(name: "Test Co")
    Membership.create!(user: @user, organization: @organization, role: :owner)
    Account.create!(organization: @organization, name: "Checking", account_type: :bank, balance_cents: 10_000_00)
  end

  test "signed in user sees dashboard" do
    sign_in_as(@user)
    assert_text "Dashboard"
    assert_text "Cash on hand"
    assert_text "$10,000.00"
  end
end
