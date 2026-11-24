# frozen_string_literal: true

class BoulderPhotosController < ApplicationController
  before_action :get_boulder
  before_action :authorize_user, except: :index

  def index; end

  def create
    @boulder_photo = BoulderPhoto.new(
      boulder: @boulder,
      user: current_user,
      caption: photo_params[:caption],
      image: photo_params[:image]
    )

    if @boulder_photo.save
      render json: @boulder_photo.as_json.merge(
        image_url: rails_blob_url(
          @boulder_photo.image,
          host: request.host_with_port,
          protocol: "http"
        )
      ), status: :created
    else
      render json: { errors: @boulder_photo.errors.as_json(full_messages: true) }, status: :unprocessable_entity
    end
  end

  def destroy
    boulder_photo = BoulderPhoto.find_by(id: params[:id])
    render json: { error: "No boulder photo with that id" }, status: :not_found and return unless boulder_photo.present?
    render json: { error: "Photo does not belong to the selected boulder with id #{@boulder.id}"}, status: :unprocessable_entity and return unless @boulder.id == boulder_photo.boulder_id

    if boulder_photo.destroy
      redirect_to :boulder_boulder_photos
    else
      render json: { success: false}, status: :unprocessable_entity
    end
  end


  private

  def photo_params
    params.require(:boulder_photo).permit(:caption, :image)
  end

  def get_boulder
    @boulder = Boulder.find_by(id: params[:boulder_id])
    render json: { error: "No boulder with that id" }, status: :not_found and return unless @boulder.present?
  end

  def authorize_user
    render json: {
        error: "You are not authorized to add images to this boulder"
      }, status: :unauthorized and return unless current_user == @boulder.created_by
  end
end
