class InvoicePolicy < ApplicationPolicy
  def mark_paid?
    can_write? && !record.paid? && !record.void?
  end
end
