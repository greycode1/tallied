class Transaction < ApplicationRecord
  include OrganizationScoped
  include DollarAmountAttribute

  self.table_name = "transactions"

  belongs_to :account
  belongs_to :category, optional: true
  belongs_to :contact, optional: true
  belongs_to :created_by, class_name: "User"
  belongs_to :transfer_account, class_name: "Account", optional: true

  enum :transaction_type, { income: 0, expense: 1, transfer: 2 }

  dollar_amount_field :amount, cents_column: :amount_cents
  validates :description, :occurred_on, presence: true
  validate :transfer_requires_destination, if: :transfer?

  scope :recent, -> { order(occurred_on: :desc, created_at: :desc) }
  scope :in_period, ->(from, to) { where(occurred_on: from..to) }

  def amount_dollars
    amount_cents / 100.0
  end

  private

  def transfer_requires_destination
    errors.add(:transfer_account, "must be present for transfers") if transfer_account.blank?
    errors.add(:transfer_account, "must differ from source account") if transfer_account_id == account_id
  end
end
