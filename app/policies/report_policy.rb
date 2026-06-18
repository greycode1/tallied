class ReportPolicy < ApplicationPolicy
  def profit_and_loss?
    membership.present?
  end
end
