class Tags < ActiveRecord::Migration[8.1]
  def change
    create_table :tags do |t|
      t.string :tag, null: false, index: true, limit: 45
      t.string :category, index: true, limit: 45

      t.timestamps
    end
  end
end
