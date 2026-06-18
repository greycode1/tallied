class CreateContacts < ActiveRecord::Migration[8.1]
  def change
    create_table :contacts do |t|
      t.references :organization, null: false, foreign_key: true
      t.integer :contact_type, null: false, default: 0
      t.string :name, null: false
      t.string :email
      t.string :phone
      t.text :address
      t.string :tax_id

      t.timestamps
    end

    add_index :contacts, [ :organization_id, :contact_type ]
    add_index :contacts, [ :organization_id, :name ]
  end
end
