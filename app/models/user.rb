class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :memberships, dependent: :destroy
  has_many :organizations, through: :memberships
  has_many :created_transactions, class_name: "Transaction", foreign_key: :created_by_id, dependent: :nullify
  has_many :created_invoices, class_name: "Invoice", foreign_key: :created_by_id, dependent: :nullify
  has_many :created_expenses, class_name: "Expense", foreign_key: :created_by_id, dependent: :nullify

  validates :name, presence: true
end
