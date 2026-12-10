require 'rails_helper'

RSpec.describe 'Users', type: :request do
  describe '#create' do
    it 'creates a new user and sets the session' do
      post '/users', params: { user: {
        username: 'Toby',
        password: 'secret',
        first_name: 'Toby',
        last_name: 'Roberts'
      }, format: :json }

      expect(response.status).to eq 201
      expect(session[:user_id]).to be
    end
  end

  describe '#home_stats' do
    it 'returns 401 if user not logged in' do
      create :user, password: 'password'

      get "/home_stats", params: { format: :json, stats: {} }
      expect(response.status).to eq 401
    end

    # This is more of a feature test and doesn't belong here - need to find the right place for this test
    it 'produces expected stats for user' do
      user = create :user, password: 'password'
      post '/login', params: { user: { username: user.username, password: 'password' } }

      session1 = Session.create(user: user, gym_name: 'Vital', date: Time.zone.today - 31.days)
      session2 = Session.create(user: user, gym_name: 'Vital', date: Time.zone.today - 10.days)
      boulder1 = Boulder.create(
        vgrade_range_min: 7,
        vgrade_range_max: 9,
        self_grade: 8,
        incline: 'mild',
        boulder_type: 'Indoor',
        nickname: 'burp',
        created_by_id: user.id
      )
      boulder2 = Boulder.create(
        vgrade_range_min: 5,
        vgrade_range_max: 5,
        self_grade: 5,
        incline: 'moderate',
        boulder_type: 'Indoor',
        nickname: 'hiccup',
        created_by_id: user.id
      )
      SessionClimb.create(session_id: session1.id, user_id: user.id, boulder_id: boulder1.id, attempts: 1, percent_finished: 100)
      SessionClimb.create(session_id: session1.id, user_id: user.id, boulder_id: boulder2.id, attempts: 10, percent_finished: 80)
      SessionClimb.create(session_id: session2.id, user_id: user.id, boulder_id: boulder2.id, attempts: 15, percent_finished: 100)

      get "/home_stats", params: {
        format: :json,
        stats: {grade_range: (5..9).to_a, date_range: [session1.date, session2.date]}
      }
      result = JSON.parse(response.body)
      overall = result['overall']
      past_month = result['past_month']

      expect(response.status).to eq 200
      expect(overall['total_sessions']).to eq 2
      expect(overall['highest_grade']).to eq 9
      expect(overall['avg_sent_grade']).to eq 7
      expect(overall['most_frequented_gym']).to eq 'Vital'
      expect(overall['sends_by_grade']).to match_array [ { "vgrade" => 9, "sends" => 1 }, { "vgrade" => 5, "sends" => 1 } ]
      expect(past_month['total_sessions']).to eq 1
      expect(past_month['highest_grade']).to eq 5
      expect(past_month['avg_sent_grade']).to eq 5
      expect(past_month['most_frequented_gym']).to eq 'Vital'
      expect(past_month['sends_by_grade']).to match_array [ { "vgrade" => 5, "sends" => 1 } ]
    end
  end
end
