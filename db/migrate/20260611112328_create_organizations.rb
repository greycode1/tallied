class CreateOrganizations < ActiveRecord::Migration[8.1]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :legal_name
      t.string :tax_id
      t.string :default_currency, null: false, default: "usd"
      t.date :fiscal_year_start
      t.text :address

      t.timestamps
    end
  end
end
