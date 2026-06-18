class ContactsController < ApplicationController
  before_action :set_contact, only: [ :show, :edit, :update ]

  def index
    @contacts = policy_scope(Contact).ordered
    @contacts = @contacts.where(contact_type: params[:type]) if params[:type].present?
    authorize Contact
  end

  def show
  end

  def new
    @contact = current_organization.contacts.build(contact_type: params[:type] || :customer)
    authorize @contact
  end

  def create
    @contact = current_organization.contacts.build(contact_params)
    authorize @contact

    if @contact.save
      redirect_to @contact, notice: "Contact created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @contact.update(contact_params)
      redirect_to @contact, notice: "Contact updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_contact
    @contact = policy_scope(Contact).find(params[:id])
    authorize @contact
  end

  def contact_params
    params.require(:contact).permit(:name, :email, :phone, :address, :tax_id, :contact_type)
  end
end
