class Organization < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :accounts, dependent: :destroy
  has_many :categories, dependent: :destroy
  has_many :contacts, dependent: :destroy
  has_many :transactions, dependent: :destroy
  has_many :invoices, dependent: :destroy
  has_many :expenses, dependent: :destroy
  has_one_attached :logo

  validates :name, presence: true
  validates :default_currency, presence: true
end
