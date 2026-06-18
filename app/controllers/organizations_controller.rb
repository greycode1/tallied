class OrganizationsController < ApplicationController
  skip_before_action :ensure_organization!, only: [ :new, :create ]

  def new
    @organization = Organization.new
  end

  def create
    @organization = Organization.new(organization_params)
    success = false

    ActiveRecord::Base.transaction do
      unless @organization.save
        raise ActiveRecord::Rollback
      end

      Membership.create!(user: current_user, organization: @organization, role: :owner)
      success = true
    end

    if success
      session[:organization_id] = @organization.id
      redirect_to root_path, notice: "Organization created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @organization = current_organization
    authorize @organization
  end

  def update
    @organization = current_organization
    authorize @organization

    if @organization.update(organization_params)
      redirect_to edit_organization_path, notice: "Organization updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def organization_params
    params.require(:organization).permit(:name, :legal_name, :tax_id, :address, :default_currency, :fiscal_year_start, :logo)
  end
end
