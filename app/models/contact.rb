class Contact < ApplicationRecord
  include OrganizationScoped

  enum :contact_type, { customer: 0, vendor: 1 }

  has_many :invoices, dependent: :restrict_with_exception
  has_many :expenses, dependent: :nullify
  has_many :transactions, dependent: :nullify

  validates :name, presence: true

  scope :customers, -> { where(contact_type: :customer) }
  scope :vendors, -> { where(contact_type: :vendor) }
  scope :ordered, -> { order(:name) }
end
