module ApplicationHelper
  def format_money(cents, currency: "usd")
    unit = currency.to_s.downcase == "usd" ? "$" : "#{currency.to_s.upcase} "
    number_to_currency(cents / 100.0, unit: unit)
  end

  def status_badge_class(status)
    case status.to_s
    when "paid", "approved" then "bg-emerald-100 text-emerald-800"
    when "pending", "draft" then "bg-amber-100 text-amber-800"
    when "sent" then "bg-blue-100 text-blue-800"
    when "overdue", "rejected" then "bg-red-100 text-red-800"
    when "void" then "bg-stone-100 text-stone-600"
    else "bg-stone-100 text-stone-700"
    end
  end
end
