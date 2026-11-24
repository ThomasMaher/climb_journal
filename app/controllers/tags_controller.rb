# frozen_string_literal: true

class TagsController < ApplicationController
  def index
    render json: Tag.all.order(:category)
  end
end