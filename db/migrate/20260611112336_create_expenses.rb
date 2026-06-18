class CreateExpenses < ActiveRecord::Migration[8.1]
  def change
    create_table :expenses do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :contact, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: true
      t.references :created_by, null: false, foreign_key: { to_table: :users }
      t.references :approved_by, foreign_key: { to_table: :users }
      t.references :transaction, foreign_key: true
      t.integer :status, null: false, default: 0
      t.integer :amount_cents, null: false
      t.string :currency, null: false, default: "usd"
      t.string :description, null: false
      t.date :expense_date, null: false

      t.timestamps
    end

    add_index :expenses, [ :organization_id, :status ]
    add_index :expenses, [ :organization_id, :expense_date ]
  end
end
