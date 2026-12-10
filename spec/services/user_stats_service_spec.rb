require 'rails_helper'

RSpec.describe 'UserStatsService' do
  before do
    user = create :user
    session2 = create :session, id: 1, gym_name: 'GP81', date: Time.zone.today - 1.day, user_id: user.id
    session1 = create :session, id: 2, gym_name: 'Vital', date: Time.zone.today - 31.days, user_id: user.id
    b = create(
          :boulder,
          vgrade_range_min: 14,
          vgrade_range_max: 15,
          created_by_id: user.id,
          nickname: 'test1'
    )
    create(
      :session_climb,
      user_id: user.id,
      session_id: session2.id,
      boulder_id: b.id,
      percent_finished: 100,
      attempts: 1
    )

    b2 = create(
          :boulder,
          vgrade_range_min: 16,
          vgrade_range_max: 17,
          created_by_id: user.id,
          nickname: 'test2'
    )
    create(
      :session_climb,
      user_id: user.id,
      session_id: session1.id,
      boulder_id: b2.id,
      percent_finished: 100,
      attempts: 1
    )

    b3 = create(
          :boulder,
          vgrade_range_min: 16,
          vgrade_range_max: 17,
          created_by_id: user.id,
          nickname: 'test3'
    )
    create(
      :session_climb,
      user_id: user.id,
      session_id: session2.id,
      boulder_id: b3.id,
      percent_finished: 25,
      attempts: 10
    )
  end
  let(:user) { User.last }
  let(:service) { UserStatsService.new(User.last) }
  let(:session1) { Session.find(2) }
  let(:session2) { Session.find(1) }
  let(:boulder1) { Boulder.find_by(nickname: 'test1') }

  describe '#total_sessions' do
    it 'produces count of all existing sessions for a user' do
      expect(service.run[:total_sessions]).to eq 2
    end

    it 'produces count of sessions within a time period for a user' do
      expect(service.run(days_ago: 30)[:total_sessions]).to eq 1
    end
  end

  describe '#highest_grade_sent' do
    it 'produces highest grade sent based on max vgrade range' do
      expect(service.run[:highest_grade]).to eq 17
    end

    it 'produces highest grade sent within a period based on max vgrade range' do
      expect(service.run(days_ago: 30)[:highest_grade]).to eq 15
    end
  end

  describe '#sends_over_time' do
    it 'produces data for sends over a period of time' do
      # Add an extra climb to ensure grouping works as expected
      additional_send = create(
              :boulder,
              vgrade_range_min: 14,
              vgrade_range_max: 15,
              created_by_id: user.id,
              nickname: 'additional_send'
            )
      create(
        :session_climb,
        user_id: user.id,
        session_id: session2.id,
        boulder_id: additional_send.id,
        percent_finished: 100,
        attempts: 1
      )
      result = service.sends_over_time((14..17).to_a, [session1.date, session2.date])

      expect(result.count).to eq 2
      expect(result[0][:date]).to eq session1.date
      expect(result[1][:date]).to eq session2.date
      expect(result[0][:v14]).to eq 0
      expect(result[0][:v15]).to eq 0
      expect(result[0][:v16]).to eq 0
      expect(result[0][:v17]).to eq 1
      expect(result[1][:v14]).to eq 0
      expect(result[1][:v15]).to eq 2
      expect(result[1][:v16]).to eq 0
      expect(result[1][:v17]).to eq 0
    end

    it 'Does not pull in session data outside of data range' do
      old_session = create :session, gym_name: 'V', date: session1.date - 1.day, user_id: user.id
      new_session = create :session, gym_name: 'V', date: session2.date + 1.day, user_id: user.id
      b_id = Boulder.last.id
      create(
        :session_climb,
        user_id: user.id,
        session_id: old_session.id,
        boulder_id: b_id,
        percent_finished: 100,
        attempts: 10
      )
      create(
        :session_climb,
        user_id: user.id,
        session_id: new_session.id,
        boulder_id: b_id,
        percent_finished: 100,
        attempts: 10
      )
      result = service.sends_over_time((14..17).to_a, [session1.date, session2.date])

      expect(result.count).to eq 2
      expect(result[0][:date]).to eq session1.date
      expect(result[1][:date]).to eq session2.date
    end

    it 'excludes climbs which have not been sent' do
      unsent = create(
        :boulder,
        vgrade_range_min: 14,
        vgrade_range_max: 15,
        created_by_id: user.id,
        nickname: 'testunsent'
      )
      create(
        :session_climb,
        user_id: user.id,
        session_id: session2.id,
        boulder_id: unsent.id,
        percent_finished: 99,
        attempts: 1
      )
      result = service.sends_over_time((14..17).to_a, [session1.date, session2.date])

      expect(result.count).to eq 2
      expect(result[0][:v14]).to eq 0
      expect(result[0][:v15]).to eq 0
      expect(result[0][:v16]).to eq 0
      expect(result[0][:v17]).to eq 1
      expect(result[1][:v14]).to eq 0
      expect(result[1][:v15]).to eq 1
      expect(result[1][:v16]).to eq 0
      expect(result[1][:v17]).to eq 0
    end
  end
end
