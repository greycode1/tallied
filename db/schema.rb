# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_11_112336) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts", force: :cascade do |t|
    t.integer "account_type", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.integer "balance_cents", default: 0, null: false
    t.datetime "created_at", null: false
    t.string "currency", default: "usd", null: false
    t.string "name", null: false
    t.bigint "organization_id", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "name"], name: "index_accounts_on_organization_id_and_name"
    t.index ["organization_id"], name: "index_accounts_on_organization_id"
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "categories", force: :cascade do |t|
    t.integer "category_type", default: 0, null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "organization_id", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "name"], name: "index_categories_on_organization_id_and_name", unique: true
    t.index ["organization_id"], name: "index_categories_on_organization_id"
  end

  create_table "contacts", force: :cascade do |t|
    t.text "address"
    t.integer "contact_type", default: 0, null: false
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name", null: false
    t.bigint "organization_id", null: false
    t.string "phone"
    t.string "tax_id"
    t.datetime "updated_at", null: false
    t.index ["organization_id", "contact_type"], name: "index_contacts_on_organization_id_and_contact_type"
    t.index ["organization_id", "name"], name: "index_contacts_on_organization_id_and_name"
    t.index ["organization_id"], name: "index_contacts_on_organization_id"
  end

  create_table "expenses", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "amount_cents", null: false
    t.bigint "approved_by_id"
    t.bigint "category_id", null: false
    t.bigint "contact_id"
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.string "currency", default: "usd", null: false
    t.string "description", null: false
    t.date "expense_date", null: false
    t.bigint "organization_id", null: false
    t.integer "status", default: 0, null: false
    t.bigint "transaction_id"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_expenses_on_account_id"
    t.index ["approved_by_id"], name: "index_expenses_on_approved_by_id"
    t.index ["category_id"], name: "index_expenses_on_category_id"
    t.index ["contact_id"], name: "index_expenses_on_contact_id"
    t.index ["created_by_id"], name: "index_expenses_on_created_by_id"
    t.index ["organization_id", "expense_date"], name: "index_expenses_on_organization_id_and_expense_date"
    t.index ["organization_id", "status"], name: "index_expenses_on_organization_id_and_status"
    t.index ["organization_id"], name: "index_expenses_on_organization_id"
    t.index ["transaction_id"], name: "index_expenses_on_transaction_id"
  end

  create_table "invoice_line_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "description", null: false
    t.bigint "invoice_id", null: false
    t.decimal "quantity", precision: 10, scale: 2, default: "1.0", null: false
    t.integer "unit_price_cents", null: false
    t.datetime "updated_at", null: false
    t.index ["invoice_id"], name: "index_invoice_line_items_on_invoice_id"
  end

  create_table "invoices", force: :cascade do |t|
    t.bigint "contact_id", null: false
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.date "due_on", null: false
    t.date "issue_date", null: false
    t.text "notes"
    t.string "number", null: false
    t.bigint "organization_id", null: false
    t.integer "status", default: 0, null: false
    t.integer "subtotal_cents", default: 0, null: false
    t.integer "tax_cents", default: 0, null: false
    t.decimal "tax_rate", precision: 5, scale: 2, default: "0.0", null: false
    t.integer "total_cents", default: 0, null: false
    t.bigint "transaction_id"
    t.datetime "updated_at", null: false
    t.index ["contact_id"], name: "index_invoices_on_contact_id"
    t.index ["created_by_id"], name: "index_invoices_on_created_by_id"
    t.index ["organization_id", "number"], name: "index_invoices_on_organization_id_and_number", unique: true
    t.index ["organization_id", "status"], name: "index_invoices_on_organization_id_and_status"
    t.index ["organization_id"], name: "index_invoices_on_organization_id"
    t.index ["transaction_id"], name: "index_invoices_on_transaction_id"
  end

  create_table "memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "organization_id", null: false
    t.integer "role", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["organization_id"], name: "index_memberships_on_organization_id"
    t.index ["user_id", "organization_id"], name: "index_memberships_on_user_id_and_organization_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.text "address"
    t.datetime "created_at", null: false
    t.string "default_currency", default: "usd", null: false
    t.date "fiscal_year_start"
    t.string "legal_name"
    t.string "name", null: false
    t.string "tax_id"
    t.datetime "updated_at", null: false
  end

  create_table "transactions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "amount_cents", null: false
    t.bigint "category_id"
    t.bigint "contact_id"
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.string "currency", default: "usd", null: false
    t.string "description", null: false
    t.date "occurred_on", null: false
    t.bigint "organization_id", null: false
    t.boolean "reconciled", default: false, null: false
    t.integer "transaction_type", default: 0, null: false
    t.bigint "transfer_account_id"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_transactions_on_account_id"
    t.index ["category_id"], name: "index_transactions_on_category_id"
    t.index ["contact_id"], name: "index_transactions_on_contact_id"
    t.index ["created_by_id"], name: "index_transactions_on_created_by_id"
    t.index ["organization_id", "occurred_on"], name: "index_transactions_on_organization_id_and_occurred_on"
    t.index ["organization_id", "transaction_type"], name: "index_transactions_on_organization_id_and_transaction_type"
    t.index ["organization_id"], name: "index_transactions_on_organization_id"
    t.index ["transfer_account_id"], name: "index_transactions_on_transfer_account_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "accounts", "organizations"
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "categories", "organizations"
  add_foreign_key "contacts", "organizations"
  add_foreign_key "expenses", "accounts"
  add_foreign_key "expenses", "categories"
  add_foreign_key "expenses", "contacts"
  add_foreign_key "expenses", "organizations"
  add_foreign_key "expenses", "transactions"
  add_foreign_key "expenses", "users", column: "approved_by_id"
  add_foreign_key "expenses", "users", column: "created_by_id"
  add_foreign_key "invoice_line_items", "invoices"
  add_foreign_key "invoices", "contacts"
  add_foreign_key "invoices", "organizations"
  add_foreign_key "invoices", "transactions"
  add_foreign_key "invoices", "users", column: "created_by_id"
  add_foreign_key "memberships", "organizations"
  add_foreign_key "memberships", "users"
  add_foreign_key "transactions", "accounts"
  add_foreign_key "transactions", "accounts", column: "transfer_account_id"
  add_foreign_key "transactions", "categories"
  add_foreign_key "transactions", "contacts"
  add_foreign_key "transactions", "organizations"
  add_foreign_key "transactions", "users", column: "created_by_id"
end
