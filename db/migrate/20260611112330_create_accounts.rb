class CreateAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts do |t|
      t.references :organization, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :account_type, null: false, default: 0
      t.integer :balance_cents, null: false, default: 0
      t.string :currency, null: false, default: "usd"
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :accounts, [ :organization_id, :name ]
  end
end
