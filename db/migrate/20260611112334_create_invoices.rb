class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :contact, null: false, foreign_key: true
      t.references :created_by, null: false, foreign_key: { to_table: :users }
      t.references :transaction, foreign_key: true
      t.string :number, null: false
      t.integer :status, null: false, default: 0
      t.date :issue_date, null: false
      t.date :due_on, null: false
      t.decimal :tax_rate, precision: 5, scale: 2, null: false, default: 0
      t.integer :subtotal_cents, null: false, default: 0
      t.integer :tax_cents, null: false, default: 0
      t.integer :total_cents, null: false, default: 0
      t.text :notes

      t.timestamps
    end

    add_index :invoices, [ :organization_id, :number ], unique: true
    add_index :invoices, [ :organization_id, :status ]
  end
end
