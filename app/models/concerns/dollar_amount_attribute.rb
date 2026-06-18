module DollarAmountAttribute
  extend ActiveSupport::Concern

  class_methods do
    def dollar_amount_field(field, cents_column:)
      define_method(field) do
        instance_variable_get(:"@#{field}").presence || (
          public_send(cents_column).present? ? public_send(cents_column) / 100.0 : nil
        )
      end

      define_method(:"#{field}=") do |value|
        instance_variable_set(:"@#{field}", value.presence)
      end

      before_validation do
        value = instance_variable_get(:"@#{field}")
        next if value.blank?

        public_send(:"#{cents_column}=", (value.to_f * 100).round)
      end

      validates field, presence: true
      validates field, numericality: { greater_than: 0 }, allow_blank: true
    end
  end
end
