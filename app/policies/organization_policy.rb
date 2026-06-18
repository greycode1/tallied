class OrganizationPolicy < ApplicationPolicy
  def edit?
    can_manage?
  end

  def update?
    can_manage?
  end
end
