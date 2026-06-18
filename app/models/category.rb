class Category < ApplicationRecord
  include OrganizationScoped

  enum :category_type, { expense: 0, income: 1 }

  has_many :transactions, dependent: :restrict_with_exception
  has_many :expenses, dependent: :restrict_with_exception

  validates :name, presence: true, uniqueness: { scope: :organization_id }

  scope :ordered, -> { order(:name) }
end
