require "application_system_test_case"

class RegistrationsTest < ApplicationSystemTestCase
  test "user signs up with organization" do
    visit new_user_registration_path

    fill_in "Your name", with: "Jamie Lee"
    fill_in "Business name", with: "Lee Design Studio"
    fill_in "Email", with: "jamie@example.com"
    fill_in "Password", with: "password123"
    fill_in "Password confirmation", with: "password123"
    click_button "Create account"

    assert_text "Welcome to Tallied!"
    assert_text "Dashboard"

    user = User.find_by!(email: "jamie@example.com")
    assert_equal "Lee Design Studio", user.organizations.first.name
  end
end
