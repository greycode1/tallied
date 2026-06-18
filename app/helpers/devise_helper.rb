module DeviseHelper
  def devise_input_class
    "w-full border border-slate-300 rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-indigo-500"
  end

  def devise_label_class
    "block text-sm font-medium text-slate-700 mb-1"
  end

  def devise_submit_class
    "w-full bg-indigo-600 text-white py-3 rounded-lg font-semibold hover:bg-indigo-700 cursor-pointer"
  end

  def devise_link_class
    "text-indigo-600 font-medium hover:underline"
  end
end
