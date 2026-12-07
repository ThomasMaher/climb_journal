class SessionStatsService
  def initialize(session)
    @session = session
  end

  def run(highest_x: 5)
    send_stats = Proc.new do |tag|
      {
        tag: tag.tag,
        total_climbs: tag.total_climbs,
        sent_climbs: tag.sent_climbs,
        send_rate: tag.send_rate,
        attempts: tag.sent_climbs,
        average_percent_complete: tag.average_percent_complete
      }
    end

    {
      total_boulders: total_boulders,
      highest_grade_sent: highest_grade_sent,
      sends_by_grade: sends_by_grade,
      x_highest_sends_by_tag: top_x_for_tags
                                .order(sent_climbs: :desc)
                                .limit(highest_x)
                                .map(&send_stats),
      x_highest_send_rate_by_tag: top_x_for_tags
                                .order(send_rate: :desc)
                                .limit(highest_x)
                                .map(&send_stats),
      x_highest_fall_rate_by_tag: top_x_for_tags
                                .order(:fall_rate)
                                .limit(highest_x)
                                .map(&send_stats),
      x_lowest_percent_by_tag: top_x_for_tags
                                .order(:average_percent_complete)
                                .limit(highest_x)
                                .map(&send_stats)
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

  def top_x_for_tags
    Tag
      .joins(boulder_tags: {boulder: {session_climbs: :session}})
      .select(
        "tags.*",
        "COUNT(session_climbs.id) AS total_climbs",
        "AVG(session_climbs.percent_finished) AS average_percent_complete",
        "SUM(CASE WHEN session_climbs.percent_finished = 100 THEN 1 ELSE 0 END) AS sent_climbs",
        "100.0 * SUM(CASE WHEN session_climbs.percent_finished = 100 THEN 1 ELSE 0 END) / COUNT(session_climbs.id) AS send_rate",
        "100.0 * SUM(CASE WHEN session_climbs.percent_finished <> 100 THEN 1 ELSE 0 END) / COUNT(session_climbs.id) AS fall_rate"
      )
      .where("sessions.id = ?", @session.id)
      .group('tags.id')
  end
end
