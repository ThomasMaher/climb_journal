class SessionStatsService
  def initialize(session)
    @session = session
  end

  def run(highest_x: 5)
    tag_stats = Proc.new do |tag|
      {tag: tag.tag, total_climbs: tag.total_climbs, sent_climbs: tag.sent_climbs, send_rate: tag.send_rate}
    end

    {
      total_boulders: total_boulders,
      highest_grade_sent: highest_grade_sent,
      sends_by_grade: sends_by_grade,
      x_highest_sends_by_tag: top_x_tags_for_climb_stat
                                .order(sent_climbs: :desc)
                                .limit(highest_x)
                                .map(&tag_stats),
      x_highest_send_rate_by_tag: top_x_tags_for_climb_stat
                                .order(send_rate: :desc)
                                .limit(highest_x)
                                .map(&tag_stats)
    }
  end


  private

  def total_boulders
    @session.session_climbs.not_warmup.count
  end

  def highest_grade_sent
    @session.session_climbs.not_warmup.max_by(&:vgrade_range_max)&.vgrade_range_max
  end

  def sends_by_grade
    result = @session.session_climbs.joins(:boulder).not_warmup.sent

    result = result.group("boulders.vgrade_range_max").order("boulders.vgrade_range_max").count
    result.map { |grade, count| { vgrade: grade, sends: count } }
  end

  def top_x_tags_for_climb_stat
    Tag
      .joins(boulder_tags: {boulder: {session_climbs: :session}})
      .select(
        "tags.*",
        "COUNT(session_climbs.id) AS total_climbs",
        "SUM(CASE WHEN session_climbs.percent_finished = 100 THEN 1 ELSE 0 END) AS sent_climbs",
        "100.0 * SUM(CASE WHEN session_climbs.percent_finished = 100 THEN 1 ELSE 0 END) / COUNT(session_climbs.id) AS send_rate"
      )
      .where("sessions.id = ? AND session_climbs.percent_finished = 100", @session.id)
      .group('tags.id')
  end
end
