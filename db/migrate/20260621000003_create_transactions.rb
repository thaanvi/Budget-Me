class CreateTransactions < ActiveRecord::Migration[8.1]
  def change
    create_table :transactions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.string :description, null: false
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string :kind, null: false
      t.date :occurred_on, null: false
      t.text :notes

      t.timestamps
    end

    add_index :transactions, [ :user_id, :occurred_on ]
    add_check_constraint :transactions, "amount > 0", name: "transactions_amount_positive"
    add_check_constraint :transactions, "kind IN ('income', 'expense')", name: "transactions_kind_valid"
  end
end
