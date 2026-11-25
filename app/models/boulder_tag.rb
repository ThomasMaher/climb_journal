# == Schema Information
#
# Table name: boulder_tags
#
#  id         :integer          not null, primary key
#  boulder_id :integer          not null
#  tag_id     :integer          not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_boulder_tags_on_boulder_id             (boulder_id)
#  index_boulder_tags_on_boulder_id_and_tag_id  (boulder_id,tag_id) UNIQUE
#  index_boulder_tags_on_tag_id                 (tag_id)
#

# frozen_string_literal: true

class BoulderTag < ApplicationRecord
  belongs_to :boulder
  belongs_to :tag

  validates :boulder_id, presence: true
  validates :tag_id,
            presence: true,
            uniqueness: { scope: :boulder_id, message: 'The boulder already has this tag.' }
end
