# == Schema Information
#
# Table name: tags
#
#  id         :integer          not null, primary key
#  tag        :string(45)       not null
#  category   :string(45)
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_tags_on_category  (category)
#  index_tags_on_tag       (tag)
#

FactoryBot.define do
  factory :tag
end
