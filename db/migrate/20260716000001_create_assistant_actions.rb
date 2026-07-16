class CreateAssistantActions < ActiveRecord::Migration[8.1]
  def change
    create_table :assistant_actions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :transaction, null: false, foreign_key: true
      t.string :action_type, null: false
      t.text :source_message, null: false
      t.timestamps
    end
  end
end
