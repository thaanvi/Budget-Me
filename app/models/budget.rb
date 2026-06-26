class Budget < ApplicationRecord
  belongs_to :user
  belongs_to :category

  before_validation :normalize_month

  validates :amount, numericality: { greater_than: 0 }
  validates :month, presence: true
  validates :category_id, uniqueness: { scope: [ :user_id, :month ], message: "already has a budget for this month" }
  validate :category_belongs_to_user

  def month=(value)
    value = Date.strptime(value, "%Y-%m") if value.is_a?(String) && value.match?(/\A\d{4}-\d{2}\z/)
    super(value)
  rescue Date::Error
    super(nil)
  end

  def spent
    user.transactions.expense.where(category: category).in_month(month).sum(:amount)
  end

  def percentage_used
    return 0 if amount.to_d.zero?

    ((spent / amount) * 100).round
  end

  private

  def normalize_month
    self.month = month.beginning_of_month if month.present?
  end

  def category_belongs_to_user
    errors.add(:category, "must belong to your account") if category && category.user_id != user_id
  end
end
