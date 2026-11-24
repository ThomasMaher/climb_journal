class BoulderTags < ActiveRecord::Migration[8.1]
  def change
    create_table :boulder_tags do |t|
      t.references :boulder, null: false, foreign_key: true
      t.references :tag, null: false, foreign_key: true

      t.timestamps

      t.index [ :boulder_id, :tag_id ], unique: true
    end
  end
end
