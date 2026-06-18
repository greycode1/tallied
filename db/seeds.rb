user = User.find_or_initialize_by(email: "owner@tallied.app")
user.assign_attributes(
  name: "Alex Owner",
  password: "password123",
  password_confirmation: "password123"
)
user.save!

org = Organization.find_or_create_by!(name: "Acme Consulting") do |organization|
  organization.legal_name = "Acme Consulting LLC"
  organization.tax_id = "12-3456789"
  organization.default_currency = "usd"
end

Membership.find_or_create_by!(user: user, organization: org) do |membership|
  membership.role = :owner
end

[ "Business Checking", "Petty Cash" ].each_with_index do |name, index|
  org.accounts.find_or_create_by!(name: name) do |account|
    account.account_type = index.zero? ? :bank : :cash
    account.balance_cents = index.zero? ? 25_000_00 : 500_00
  end
end

{
  "Sales Income" => :income,
  "Consulting Revenue" => :income,
  "Office Supplies" => :expense,
  "Software" => :expense,
  "Travel" => :expense,
  "Rent" => :expense
}.each do |name, type|
  org.categories.find_or_create_by!(name: name) do |category|
    category.category_type = type
  end
end

customer = org.contacts.find_or_create_by!(name: "Bright Labs", contact_type: :customer) do |contact|
  contact.email = "billing@brightlabs.com"
end

vendor = org.contacts.find_or_create_by!(name: "CloudHost Inc", contact_type: :vendor) do |contact|
  contact.email = "ap@cloudhost.com"
end

checking = org.accounts.find_by!(name: "Business Checking")
income_cat = org.categories.income.find_by!(name: "Consulting Revenue")
expense_cat = org.categories.expense.find_by!(name: "Software")

unless org.transactions.exists?
  Transactions::Create.call(
    organization: org,
    created_by: user,
    params: {
      account: checking,
      category: income_cat,
      contact: customer,
      transaction_type: :income,
      amount_cents: 5_000_00,
      description: "Website redesign project",
      occurred_on: 10.days.ago.to_date
    }
  )

  Transactions::Create.call(
    organization: org,
    created_by: user,
    params: {
      account: checking,
      category: expense_cat,
      contact: vendor,
      transaction_type: :expense,
      amount_cents: 99_00,
      description: "Monthly hosting",
      occurred_on: 5.days.ago.to_date
    }
  )
end

puts "Seeded Tallied demo org: owner@tallied.app / password123"
