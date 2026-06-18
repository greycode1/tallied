class ApplicationController < ActionController::Base
  include Pundit::Authorization

  allow_browser versions: :modern

  before_action :authenticate_user!, unless: :devise_controller?
  before_action :set_current_attributes
  before_action :ensure_organization!, unless: :devise_controller?
  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  helper_method :current_membership, :current_organization

  def after_sign_in_path_for(user)
    membership = user.memberships.order(:created_at).first
    session[:organization_id] = membership.organization_id if membership
    root_path
  end

  private

  def set_current_attributes
    Current.user = current_user if user_signed_in?
    Current.organization = current_organization
    Current.membership = current_membership
  end

  def current_organization
    return @current_organization if defined?(@current_organization)

    @current_organization = if session[:organization_id].present?
      current_user&.organizations&.find_by(id: session[:organization_id])
    else
      current_user&.memberships&.order(:created_at)&.first&.organization
    end
  end

  def current_membership
    return unless current_user && current_organization

    @current_membership ||= current_user.memberships.find_by(organization: current_organization)
  end

  def ensure_organization!
    return if devise_controller?
    return if controller_name == "organizations" && action_name.in?(%w[new create])
    return if current_organization.present?

    redirect_to new_organization_path, alert: "Create or join an organization to continue."
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name ])
  end

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_to(request.referer || root_path)
  end

  def pundit_user
    current_membership
  end
end
