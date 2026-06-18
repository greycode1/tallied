module Users
  class RegistrationsController < Devise::RegistrationsController
    before_action :configure_permitted_parameters

    def create
      org_name = organization_name_param
      build_resource(sign_up_params)

      ActiveRecord::Base.transaction do
        resource.save!
        organization = Organization.create!(name: org_name.presence || "#{resource.name}'s Business")
        Membership.create!(user: resource, organization: organization, role: :owner)
      end

      session[:organization_id] = resource.organizations.first.id
      sign_up(resource_name, resource)
      redirect_to root_path, notice: "Welcome to Tallied!"
    rescue ActiveRecord::RecordInvalid
      clean_up_passwords resource
      set_minimum_password_length
      render :new, status: :unprocessable_entity
    end

    private

    def configure_permitted_parameters
      devise_parameter_sanitizer.permit(:sign_up, keys: [ :name ])
    end

    def sign_up_params
      super.except(:organization_name)
    end

    def organization_name_param
      params.fetch(:user, {}).permit(:organization_name)[:organization_name]
    end
  end
end
