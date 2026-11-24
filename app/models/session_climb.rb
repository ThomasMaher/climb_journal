# == Schema Information
#
# Table name: session_climbs
#
#  id               :integer          not null, primary key
#  session_id       :integer          not null
#  boulder_id       :integer          not null
#  user_id          :integer          not null
#  attempts         :integer
#  percent_finished :integer          not null
#  warmup           :boolean
#  notes            :text
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#
# Indexes
#
#  index_session_climbs_on_attempts                   (attempts)
#  index_session_climbs_on_boulder_id                 (boulder_id)
#  index_session_climbs_on_percent_finished           (percent_finished)
#  index_session_climbs_on_session_id_and_boulder_id  (session_id,boulder_id) UNIQUE
#  index_session_climbs_on_user_id                    (user_id)
#  index_session_climbs_on_warmup                     (warmup)
#

class SessionClimb < ApplicationRecord
  belongs_to :boulder
  belongs_to :session
  belongs_to :user
  has_many :tags, through: :boulder

  scope :sent, -> { where(percent_finished: 100) }
  scope :warmup, -> { where(warmup: true) }
  scope :not_warmup, -> { where(warmup: [ false, nil ]) }

  attribute :warmup, default: false # Temp fix - actual fix is in migration file

  validates :attempts, numericality: { greater_than_or_equal_to: 0 }
  validates :percent_finished, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :notes, length: { maximum: 400 }, allow_nil: true
  validates :boulder_id, uniqueness: {
    scope: :session_id,
    message: "has already been added to this session"
  }

  before_validation :set_initial_state

  delegate :vgrade_range_max, to: :boulder
  delegate :date, to: :session


  private

  def set_initial_state
    self.attempts = 0 if self.attempts.nil?
    self.percent_finished = 0 if self.percent_finished.nil?
  end
end
