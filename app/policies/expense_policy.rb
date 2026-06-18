class ExpensePolicy < ApplicationPolicy
  def approve?
    can_approve? && record.pending?
  end

  def mark_paid?
    can_approve? && record.approved?
  end
end
