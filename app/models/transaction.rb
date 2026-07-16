class Transaction < ApplicationRecord
  KINDS = %w[income expense].freeze

  belongs_to :user
  belongs_to :category
  has_many :assistant_actions, foreign_key: :transaction_id, inverse_of: :recorded_transaction, dependent: :destroy

  scope :newest_first, -> { order(occurred_on: :desc, created_at: :desc) }
  scope :in_month, ->(date) { where(occurred_on: date.beginning_of_month..date.end_of_month) }
  scope :income, -> { where(kind: "income") }
  scope :expense, -> { where(kind: "expense") }

  validates :description, presence: true, length: { maximum: 100 }
  validates :amount, numericality: { greater_than: 0 }
  validates :kind, inclusion: { in: KINDS }
  validates :occurred_on, presence: true
  validate :category_belongs_to_user

  private

  def category_belongs_to_user
    errors.add(:category, "must belong to your account") if category && category.user_id != user_id
  end
end
