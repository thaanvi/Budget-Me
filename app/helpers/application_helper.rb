module ApplicationHelper
  def nav_link(label, path, icon)
    active = current_page?(path) || (path != root_path && request.path.start_with?(path))
    link_to path, class: class_names("nav-link", active: active) do
      tag.span(icon, class: "nav-icon", aria: { hidden: true }) + tag.span(label)
    end
  end

  def money(amount)
    number_to_currency(amount || 0)
  end

  def month_path(path, month)
    public_send(path, month: month.strftime("%Y-%m"))
  end

  def brown_category_color(color)
    normalized = color.to_s.upcase
    Category::LEGACY_COLORS.fetch(normalized, Category::DEFAULT_COLORS.include?(normalized) ? normalized : Category::DEFAULT_COLORS.first)
  end
end
