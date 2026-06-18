class Invoice < ApplicationRecord
  include OrganizationScoped

  belongs_to :contact
  belongs_to :created_by, class_name: "User"
  belongs_to :payment_transaction, class_name: "Transaction", foreign_key: :transaction_id, optional: true
  has_many :line_items, class_name: "InvoiceLineItem", dependent: :destroy

  accepts_nested_attributes_for :line_items, allow_destroy: true, reject_if: :all_blank

  enum :status, { draft: 0, sent: 1, paid: 2, overdue: 3, void: 4 }

  validates :number, :issue_date, :due_on, presence: true
  validates :number, uniqueness: { scope: :organization_id }
  validates :line_items, presence: true
  validates_associated :line_items
  validate :contact_must_be_customer

  before_validation :assign_number, on: :create
  before_validation :recalculate_totals!

  scope :recent, -> { order(issue_date: :desc) }
  scope :outstanding, -> { where(status: [ :sent, :overdue ]) }

  def recalculate_totals!
    self.subtotal_cents = line_items.sum(&:line_total_cents)
    self.tax_cents = (subtotal_cents * tax_rate.to_f / 100.0).round
    self.total_cents = subtotal_cents + tax_cents
  end

  private

  def assign_number
    return if number.present?

    year = Date.current.year
    prefix = "INV-#{year}-"
    last = organization.invoices.where("number LIKE ?", "#{prefix}%").order(number: :desc).limit(1).pick(:number)
    sequence = last ? last.delete_prefix(prefix).to_i + 1 : 1
    self.number = format("%s%04d", prefix, sequence)
  end

  def contact_must_be_customer
    errors.add(:contact, "must be a customer") unless contact&.customer?
  end
end
