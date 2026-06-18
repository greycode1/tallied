class Account < ApplicationRecord
  include OrganizationScoped

  attr_writer :opening_balance

  def opening_balance
    @opening_balance || (balance_cents.zero? ? nil : balance_cents / 100.0)
  end

  before_validation :sync_opening_balance, on: :create

  def sync_opening_balance
    return if opening_balance.blank?

    self.balance_cents = (opening_balance.to_f * 100).round
  end

  enum :account_type, { bank: 0, cash: 1, credit_card: 2, accounts_receivable: 3, accounts_payable: 4 }

  has_many :transactions, dependent: :restrict_with_exception

  validates :name, presence: true
  validates :balance_cents, numericality: { only_integer: true }

  scope :active_accounts, -> { where(active: true) }
  scope :ordered, -> { order(:name) }

  def balance_dollars
    balance_cents / 100.0
  end
end
