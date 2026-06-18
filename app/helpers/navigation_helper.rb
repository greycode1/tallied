module NavigationHelper
  def sidebar_link(label, path)
    active = current_page?(path) || (path != root_path && request.path.start_with?(path))
    classes = active ? "bg-slate-800 text-white" : "text-slate-300 hover:bg-slate-800 hover:text-white"
    link_to label, path, class: "block px-3 py-2 rounded-lg font-medium #{classes}"
  end
end
