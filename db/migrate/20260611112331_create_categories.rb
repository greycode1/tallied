class CreateCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :categories do |t|
      t.references :organization, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :category_type, null: false, default: 0

      t.timestamps
    end

    add_index :categories, [ :organization_id, :name ], unique: true
  end
end
