class UpdateBoulders < ActiveRecord::Migration[8.1]
  def up
    remove_column :boulders, :rating

    change_column :boulders, :incline, :string, using: <<~SQL
        CASE
            WHEN incline <= 0  THEN 'slab'
            WHEN incline <= 20 THEN 'mild'
            WHEN incline <= 55 THEN 'moderate'
            WHEN incline > 55  THEN 'intense'
        END
    SQL
  end

  def down
    change_column :boulders, :incline, :integer, using: <<~SQL
        CASE
            WHEN incline = 'slab'     THEN 0
            WHEN incline = 'mild'     THEN 15
            WHEN incline = 'moderate' THEN 45
            WHEN incline = 'intense'  THEN 75
        END
    SQL
  end
end
