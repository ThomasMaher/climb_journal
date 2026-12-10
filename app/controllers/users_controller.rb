class UsersController < ApplicationController
  skip_before_action :authenticate_user!, only: :create

  def home_stats
    user = User.includes(:sessions, session_climbs: :boulder).find(current_user.id)
    @user_stats = UserStatsService.new(user)

    date_range = stats_params[:date_range].present? ? stats_params[:date_range] : [Time.zone.today - 3.months, Time.zone.today]
    grade_type = stats_params[:grade_type].present? ? stats_params[:grade_type] : UserStatsService::DEFAULT_VGRADE_TYPE
    grade_range = if stats_params[:grade_range].present?
                    stats_params[:grade_range]
                  else
                    r = user
                      .sessions
                      .joins(session_climbs: :boulder)
                      .range(date_range)
                      .group("boulders.vgrade_range_max")
                      .order("boulders.vgrade_range_max")
                      .select("MIN(boulders.vgrade_range_max), MAX(boulders.vgrade_range_max)")
                    (r[0][:min]..r[-1][:max]).to_a
                  end

    render json: {
      overall: @user_stats.run,
      past_month: @user_stats.run(days_ago: 30),
      sends_over_time: @user_stats.sends_over_time(grade_range, date_range, grade_type)
    }
  end

  def create
    user = User.new(user_params)

    if user.save
      session[:user_id] = user.id
      render :show, status: :created
    else
      render json: { errors: user.errors.as_json(full_messages: true) }, status: :unprocessable_entity
    end
  end


  private

  def user_params
    params.require(:user).permit(:username, :first_name, :last_name, :password)
  end

  def stats_params
    params.require(:stats).permit(:grade_range, :date_range, :grade_type)
  end

  def boulder_type_string

  end
end
