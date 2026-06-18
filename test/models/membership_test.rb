require "test_helper"

class MembershipTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(name: "Role Tester", email: "roles@test.com", password: "password123", password_confirmation: "password123")
    @org = Organization.create!(name: "Role Co")
  end

  test "owner can manage and write" do
    membership = Membership.create!(user: @user, organization: @org, role: :owner)

    assert membership.can_manage_members?
    assert membership.can_write_financials?
    assert membership.can_approve_expenses?
  end

  test "viewer is read only" do
    membership = Membership.create!(user: @user, organization: @org, role: :viewer)

    assert_not membership.can_write_financials?
    assert membership.read_only?
  end
end
