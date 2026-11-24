require 'rails_helper'

RSpec.describe "Boulder Photos", type: :request do
  describe '#create' do
    before do
      user = create :user, first_name: 'Yufei', last_name: 'Pan', password: 'password'
      create :boulder, created_by: user, nickname: 'Test Boulder'
      post '/login', params: { user: { username: user.username, password: 'password' } }
    end
    let(:boulder) { Boulder.last }

    it 'creates a valid boulder' do
      initial_count = BoulderPhoto.count
      post "/boulders/#{boulder.id}/boulder_photos", params: {
        format: :json,
        boulder_photo: {
          caption: 'Test 1',
          image: fixture_file_upload('spec/fixtures/files/boulder1.jpg', 'image/jpeg')
        }
      }

      expect(response).to have_http_status(:created)
      expect(BoulderPhoto.last.caption).to eq('Test 1')
      expect(BoulderPhoto.last.image).to be_attached
      expect(BoulderPhoto.count).to eq(initial_count + 1)
    end

    it 'responds with 404 if boulder does not exist' do
      post "/boulders/-2/boulder_photos", params: {
        format: :json,
        boulder_photo: {
          caption: 'Test 1',
          image: fixture_file_upload('spec/fixtures/files/boulder1.jpg', 'image/jpeg')
        }
      }

      expect(response).to have_http_status(:not_found)
      expect(JSON.parse(response.body)).to eq( "error" => "No boulder with that id" )
    end

    it 'responds with 401 if user did not create the associated boulder' do
      new_user = create :user, password: 'password'
      other_boulder = create :boulder, created_by: new_user, nickname: 'V2'

      post "/boulders/#{other_boulder.id}/boulder_photos", params: {
        format: :json,
        boulder_photo: {
          caption: 'Test 1',
          image: fixture_file_upload('spec/fixtures/files/boulder1.jpg', 'image/jpeg')
        }
      }

      expect(response).to have_http_status(:unauthorized)
      expect(JSON.parse(response.body)).to eq( "error" => "You are not authorized to add images to this boulder" )
    end

    it 'responds with 403 with errors if photo is invalid' do
      post "/boulders/#{boulder.id}/boulder_photos", params: {
        format: :json,
        boulder_photo: { caption: 'Test 1'*100 }
      }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)['errors']['caption']).to include( "Caption is too long (maximum is 100 characters)" )
      expect(JSON.parse(response.body)['errors']['image']).to include( "Image can't be blank" )
    end
  end

  describe '#destroy' do
    before do
      user = create :user, first_name: 'Yufei', last_name: 'Pan', password: 'password'
      boulder = create :boulder, created_by: user, nickname: 'Test Boulder'
      create :boulder_photo, boulder: boulder, user: user, caption: 'test', image: fixture_file_upload('spec/fixtures/files/boulder1.jpg', 'image/jpeg')
      post '/login', params: { user: { username: user.username, password: 'password' } }
    end
    let(:user) { User.last }
    let(:boulder) { Boulder.find_by(nickname: 'Test Boulder') }
    let(:boulder_photo) { BoulderPhoto.find_by(caption: 'test') }

    it 'deletes a boulder photo' do
      delete "/boulders/#{boulder.id}/boulder_photos/#{boulder_photo.id}", params: { format: :json }

      expect(response).to have_http_status(:redirect)
    end

    it 'returns 404 if the user did not create the boulder' do
      other_user = create :user
      other_boulder = create :boulder, created_by: other_user, nickname: 'Other Boulder'
      other_boulder_photo = create :boulder_photo, boulder: other_boulder, user: other_user, caption: '', image: fixture_file_upload('spec/fixtures/files/boulder1.jpg', 'image/jpeg')

      delete "/boulders/#{other_boulder.id}/boulder_photos/#{other_boulder_photo.id}", params: { format: :json }

      expect(response).to have_http_status(:unauthorized)
    end

    it 'returns 401 if the boulder photo does not exist' do
      delete "/boulders/#{boulder.id}/boulder_photos/-1", params: { format: :json }

      expect(response).to have_http_status(:not_found)
    end

    it 'returns 403 if boulder photo is not associated with selected boulder' do
      other_boulder = create :boulder, created_by: user, nickname: 'Other Boulder test', vgrade_range_min: 5, vgrade_range_max: 5
      other_boulder_photo = create :boulder_photo, boulder: other_boulder, user: user, caption: '', image: fixture_file_upload('spec/fixtures/files/boulder1.jpg', 'image/jpeg')

      delete "/boulders/#{boulder.id}/boulder_photos/#{other_boulder_photo.id}", params: { format: :json }

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it 'returns success: false if boulder cannot be destroyed' do
      allow_any_instance_of(BoulderPhoto).to receive(:destroy).and_return(false)
      delete "/boulders/#{boulder.id}/boulder_photos/#{boulder_photo.id}", params: { format: :json }

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)['success']).to eq false
    end
  end
end
