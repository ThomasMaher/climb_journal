# frozen_string_literal: true

class BoulderTag < ApplicationRecord
  belongs_to :boulder
  belongs_to :tag

  validates :boulder_id, presence: true
  validates :tag_id,
            presence: true,
            uniqueness: { scope: :boulder_id, message: 'The boulder already has this tag.' }
end
