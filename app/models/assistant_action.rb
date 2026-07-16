class AssistantAction < ApplicationRecord
  belongs_to :user
  belongs_to :recorded_transaction, class_name: "Transaction", foreign_key: :transaction_id, inverse_of: :assistant_actions

  validates :action_type, inclusion: { in: %w[create_transaction] }
end
