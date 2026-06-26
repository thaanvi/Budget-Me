class Category < ApplicationRecord
  COLOR_OPTIONS = {
    "Espresso" => "#6F4E37", "Walnut" => "#8B6F47", "Terracotta" => "#A26745",
    "Taupe" => "#9C7A5B", "Caramel" => "#B08968", "Sand" => "#C2A878"
  }.freeze
  DEFAULT_COLORS = COLOR_OPTIONS.values.freeze
  LEGACY_COLORS = {
    "#6C5CE7" => "#6F4E37", "#00B894" => "#8B6F47", "#E17055" => "#A26745",
    "#0984E3" => "#9C7A5B", "#E84393" => "#B08968", "#FDCB6E" => "#C2A878"
  }.freeze

  belongs_to :user
  has_many :transactions, dependent: :restrict_with_error
  has_many :budgets, dependent: :restrict_with_error

  before_validation :normalize_color

  validates :name, presence: true, length: { maximum: 40 }, uniqueness: { scope: :user_id, case_sensitive: false }
  validates :color, inclusion: { in: DEFAULT_COLORS }

  def display_color
    normalized = color.to_s.upcase
    LEGACY_COLORS.fetch(normalized, DEFAULT_COLORS.include?(normalized) ? normalized : DEFAULT_COLORS.first)
  end

  private

  def normalize_color
    normalized = color.to_s.upcase
    self.color = LEGACY_COLORS.fetch(normalized, normalized)
  end
end
