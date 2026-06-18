class InvoiceLineItem < ApplicationRecord
  belongs_to :invoice

  attr_writer :unit_price

  def unit_price
    @unit_price || (unit_price_cents.nil? ? nil : unit_price_cents / 100.0)
  end

  before_validation :sync_unit_price_cents

  validates :description, presence: true
  validates :quantity, numericality: { greater_than: 0 }
  validates :unit_price, presence: true
  validates :unit_price, numericality: { greater_than_or_equal_to: 0 }, allow_blank: true
  validates :unit_price_cents, numericality: { greater_than_or_equal_to: 0 }

  def sync_unit_price_cents
    return if unit_price.blank?

    self.unit_price_cents = (unit_price.to_f * 100).round
  end

  def unit_price_cents_for_calculation
    unit_price_cents.presence || (unit_price.present? ? (unit_price.to_f * 100).round : nil)
  end

  def line_total_cents
    return 0 if quantity.blank? || unit_price_cents_for_calculation.blank?

    (quantity * unit_price_cents_for_calculation).round
  end

  def total_cents
    line_total_cents
  end
end
