class CreateContactQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :contact_questions do |t|
      t.string :full_name, null: false, limit: 100
      t.string :email, null: false, limit: 254
      t.text :message, null: false

      t.timestamps
    end
  end
end
