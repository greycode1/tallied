class Expense < ApplicationRecord
  include OrganizationScoped
  include DollarAmountAttribute

  belongs_to :contact, optional: true
  belongs_to :category
  belongs_to :account
  belongs_to :created_by, class_name: "User"
  belongs_to :approved_by, class_name: "User", optional: true
  belongs_to :payment_transaction, class_name: "Transaction", foreign_key: :transaction_id, optional: true
  has_one_attached :receipt

  enum :status, { pending: 0, approved: 1, paid: 2, rejected: 3 }

  dollar_amount_field :amount, cents_column: :amount_cents
  validates :description, :expense_date, presence: true
  validate :category_must_be_expense

  scope :recent, -> { order(expense_date: :desc) }
  scope :pending_approval, -> { where(status: :pending) }

  def amount_dollars
    amount_cents / 100.0
  end

  private

  def category_must_be_expense
    errors.add(:category, "must be an expense category") unless category&.expense?
  end
end
