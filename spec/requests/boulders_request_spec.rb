require 'rails_helper'

RSpec.describe BouldersController, type: :request do
  before do
    user = create :user, password: 'password'
    post '/login', params: { user: { username: user.username, password: 'password' } }
  end
  let(:user) { User.last }

  describe '#show' do
    it 'returns data for a single specified boulder' do
      boulder = Boulder.create(
        vgrade_range_min: 2,
        vgrade_range_max: 3,
        self_grade: 3,
        boulder_type: 'Indoor',
        nickname: 'Tracy',
        created_by_id: user.id
      )

      get "/boulders/#{boulder.id}"
      expect(response.status).to eq 200
      expect(JSON.parse(response.body)['boulder_id']).to eq boulder.id
      expect(JSON.parse(response.body)['nickname']).to eq 'Tracy'
      expect(JSON.parse(response.body)['tags']).to be_empty
      expect(JSON.parse(response.body)['creator_name']).to eq user.username
    end

    it 'returns boulder tags data' do
      boulder = Boulder.create(
        vgrade_range_min: 2,
        vgrade_range_max: 3,
        self_grade: 3,
        boulder_type: 'Indoor',
        nickname: 'Tracy',
        created_by_id: user.id
      )
      crimp_tag = create :tag, tag: 'crimp', category: 'hold'
      create :boulder_tag, tag: crimp_tag, boulder: boulder

      get "/boulders/#{boulder.id}"
      expect(response.status).to eq 200
      expect(JSON.parse(response.body)['tags']).to eq [ { 'tag' => 'crimp', 'category' => 'hold', 'id' => crimp_tag.id } ]
    end

    it 'returns not found if the boulder does not exist by id' do
      get "/boulders/0"
      expect(response.status).to eq 404
    end
  end

  describe '#create' do
    it 'create a new boulder with valid params' do
      post "/boulders", params: { boulder: {
        vgrade_range_min: 2,
        vgrade_range_max: 3,
        indoor: true,
        nickname: 'test1',
        created_by_id: user.id
      }, format: :json }

      expect(response.status).to eq 200
      expect(JSON.parse(response.body)['vgrade_range_min']).to eq 2
      expect(JSON.parse(response.body)['vgrade_range_max']).to eq 3
    end

    it 'accepts nested attributes for a session_climb' do
      session = Session.create(date: Date.today, gym_name: 'Vital', user_id: user.id)
      post "/boulders", params: { format: :json, boulder: {
        vgrade_range_min: 2,
        vgrade_range_max: 3,
        indoor: true,
        nickname: 'test2',
        created_by_id: user.id,
        session_climbs_attributes: [ {
                                      session_id: session.id,
                                      user_id: user.id,
                                      attempts: 5,
                                      percent_finished: 100,
                                      notes: 'Sick boulder'
                                    } ]
      } }
      session_climb = SessionClimb.last

      expect(response.status).to eq 302
      expect(response).to redirect_to("/session_climbs/#{session_climb&.id}")
    end

    it 'does not allow two session climbs (session and boulder id must be unique together)' do
      session = Session.create(date: Date.today, gym_name: 'Vital', user_id: user.id)
      post "/boulders", params: { boulder: {
        vgrade_range_min: 2,
        vgrade_range_max: 3,
        indoor: true,
        nickname: 'test3',
        created_by_id: user.id,
        session_climbs_attributes: [ {
                                      session_id: session.id,
                                      attempts: 5,
                                      percent_finished: 100,
                                      notes: 'Sick boulder'
                                    },
                                     {
                                       session_id: session.id,
                                       attempts: 10,
                                       percent_finished: 10,
                                       notes: 'Sick boulder'
                                     } ]
      } }

      expect(response.status).to eq 422
      expect(JSON.parse(response.body)['errors']).to include("Only one session climb allowed per session")
    end

    it 'validates fields' do
      boulder_params = { boulder: {
        vgrade_range_max: 2,
        self_grade: -1,
        nickname: 'a'*51,
        rating: 0,
        boulder_type: 'Lead',
        notes: '1'*401
      } }

      post "/boulders", params: boulder_params
      expect(response.status).to eq 422
      errors = JSON.parse(response.body)['errors']
      expect(errors['vgrade_range_min']).to include('Vgrade range min can\'t be blank')
      expect(errors['vgrade_range_max']).to include('Vgrade range max must be greater than or equal to vgrade range minimum')
      expect(errors['nickname']).to include('Nickname is too long (maximum is 50 characters)')
      expect(errors['self_grade']).to include('Self grade must be greater than or equal to 0')
      expect(errors['notes']).to include('Notes is too long (maximum is 400 characters)')
      expect(errors['boulder_type']).to include('Boulder type is not included in the list')
      expect(errors['created_by_id'][0]).to include('must have a creator')
    end

    it 'validates nested attributes for a session_climb' do
      post "/boulders", params: { boulder: {
        vgrade_range_min: 2,
        vgrade_range_max: 3,
        indoor: true,
        nickname: 'test5',
        created_by_id: user.id,
        session_climbs_attributes: [ {
                                       session_id: 100,
                                       attempts: -1,
                                       percent_finished: 200,
                                       notes: 'a'*401
                                     } ]
      } }

      expect(response.status).to eq 422
      errors = JSON.parse(response.body)['errors']
      expect(errors["session_climbs.session"]).to include("Session climbs session must exist")
      expect(errors["session_climbs.attempts"]).to include("Session climbs attempts must be greater than or equal to 0")
      expect(errors["session_climbs.percent_finished"]).to include("Session climbs percent finished must be less than or equal to 100")
      expect(errors["session_climbs.notes"]).to include("Session climbs notes is too long (maximum is 400 characters)")
    end

    it 'creates boulder tags when nested attributes are present' do
      tag1 = create :tag, tag: 'power', category: 'move'
      tag2 = create :tag, tag: 'crimps', category: 'hold'
      post "/boulders", params: { boulder: {
        vgrade_range_min: 2,
        vgrade_range_max: 3,
        indoor: true,
        nickname: 'test1',
        created_by_id: user.id,
        boulder_tags_attributes: [{ tag_id: tag1.id }, { tag_id: tag2.id }]
      }, format: :json }

      expect(response.status).to eq 200
      tags = JSON.parse(response.body)['tags'].map { |tag| tag['id'] }
      expect(tags).to include(tag1.id)
      expect(tags).to include(tag2.id)
    end
  end

  describe '#user_boulder_data' do
    it 'returns not found if boulder does not exist' do
      get "/boulders/0"
      expect(response.status).to eq 404
    end

    it 'returns basic data about a user and the boulder' do
      boulder = Boulder.create(
        vgrade_range_min: 2,
        vgrade_range_max: 3,
        self_grade: 3,
        boulder_type: 'Indoor',
        nickname: 'test6',
        created_by_id: user.id
      )

      date = Time.zone.now - 5.days
      [ 2, 2, 4 ].each do |attempts|
        session = create :session, user: user
        create(
          :session_climb,
          session: session,
          user: user,
          boulder: boulder,
          attempts: attempts,
          percent_finished: 100,
          warmup: false
        )
        date += 1.day
      end

      get "/boulders/#{boulder.id}/user_boulder_data"

      expect(response.status).to eq 200
      results = JSON.parse(response.body, symbolize_names: true)
      expect(results[:total_sessions]).to eq 3
      expect(results[:current_progress]).to eq 100
      expect(results[:date_completed].to_s).to eq (Time.zone.now - 1.days).to_date.to_s
      expect(results[:last_date_climbed].to_s).to eq (Time.zone.now - 1.days).to_date.to_s
    end
  end

  describe '#index' do
    before do
      user = create :user, username: 'Erin'
      create(
        :boulder,
        nickname: 'slab 1',
        vgrade_range_min: 10,
        vgrade_range_max: 11,
        created_by_id: user.id,
        boulder_type: 'Outdoor'
      )
      create(
        :boulder,
        nickname: 'slab 2',
        vgrade_range_min: 7,
        vgrade_range_max: 7,
        created_by_id: user.id,
        boulder_type: 'Kilter Board'
      )
      create(
        :boulder,
        nickname: 'Slopers and crimps',
        vgrade_range_min: 7,
        vgrade_range_max: 7,
        created_by_id: user.id
      )
    end

    it 'returns a list of boulders' do
      boulders = Boulder.all.sort_by(&:id).map(&:nickname)

      get '/boulders', params: { format: 'json' }

      results = JSON.parse(response.body, symbolize_names: true).sort_by do |boulder|
        boulder[:boulder_id]
      end.map { |boulder| boulder[:nickname] }
      expect(results).to eq boulders
    end

    it 'returns a list of filtered boulders' do
      get '/boulders', params: {
        format: 'json',
        nickname: 'sl',
        grade: 7,
        boulder_type: 'Kilter Board'
      }

      result = JSON.parse(response.body, symbolize_names: true)[0]
      expect(result[:nickname]).to eq 'slab 2'
    end
  end
end
