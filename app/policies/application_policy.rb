class ApplicationPolicy
  attr_reader :membership, :record

  def initialize(membership, record)
    @membership = membership
    @record = record
  end

  def index?
    membership.present?
  end

  def show?
    membership.present?
  end

  def create?
    can_write?
  end

  def new?
    create?
  end

  def update?
    can_write?
  end

  def edit?
    update?
  end

  def destroy?
    can_manage?
  end

  private

  def can_write?
    membership&.can_write_financials?
  end

  def can_manage?
    membership&.can_manage_members?
  end

  def can_approve?
    membership&.can_approve_expenses?
  end

  class Scope
    def initialize(membership, scope)
      @membership = membership
      @scope = scope
    end

    def resolve
      return scope.none unless membership

      scope.for_organization(membership.organization)
    end

    private

    attr_reader :membership, :scope
  end
end
