class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: true
      t.references :category, foreign_key: true
      t.references :contact, foreign_key: true
      t.references :created_by, null: false, foreign_key: { to_table: :users }
      t.references :transfer_account, foreign_key: { to_table: :accounts }
      t.integer :transaction_type, null: false, default: 0
      t.integer :amount_cents, null: false
      t.string :currency, null: false, default: "usd"
      t.string :description, null: false
      t.date :occurred_on, null: false
      t.boolean :reconciled, null: false, default: false

      t.timestamps
    end

    add_index :transactions, [ :organization_id, :occurred_on ]
    add_index :transactions, [ :organization_id, :transaction_type ]
  end
end
