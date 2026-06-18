class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :organization

  enum :role, { member: 0, viewer: 1, accountant: 2, admin: 3, owner: 4 }

  validates :user_id, uniqueness: { scope: :organization_id }

  def can_manage_members?
    owner? || admin?
  end

  def can_write_financials?
    owner? || admin? || accountant? || member?
  end

  def can_approve_expenses?
    owner? || admin? || accountant?
  end

  def read_only?
    viewer?
  end
end
