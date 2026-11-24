# frozen_string_literal: true

class Tag < ApplicationRecord
  has_many :boulder_tags
end