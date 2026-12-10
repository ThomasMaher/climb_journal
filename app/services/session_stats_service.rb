class SessionStatsService
  def initialize(session)
    @session = session
  end

  def limited_stats
    {
      total_boulders: total_boulders,
      highest_grade_sent: highest_grade_sent,
    }
  end

  def run
    {
      total_boulders: total_boulders,
      highest_grade_sent: highest_grade_sent,
      climbs_by_grade: climbs_by_grade,
      climbs_by_tag: climbs_by_tag
    }
  end


  private

  def total_boulders
    @session.session_climbs.not_warmup.count
  end

  def highest_grade_sent
    @session.session_climbs.not_warmup.sent.max_by(&:vgrade_range_max)&.vgrade_range_max
  end

  def climbs_by_grade
    result = @session.session_climbs
                     .joins(:boulder)
                     .not_warmup
                     .select(
                       "boulders.vgrade_range_max AS grade",
                       "SUM(CASE WHEN session_climbs.percent_finished = 100 THEN 1 ELSE 0 END) AS send_count",
                       "SUM(CASE WHEN session_climbs.percent_finished = 100 THEN attempts-1 ELSE attempts END) AS falls"
                     )
                    .group("boulders.vgrade_range_max")
                    .order("boulders.vgrade_range_max")

    result.map { |stat| { vgrade: stat.grade, sends: stat.send_count, falls: stat.falls } }
  end

  def climbs_by_tag
    result = Tag
      .joins(boulder_tags: {boulder: {session_climbs: :session}})
      .select(
        "tags.*",
        "AVG(session_climbs.percent_finished) AS average_percent_complete",
        "AVG(session_climbs.attempts) AS average_number_of_attempts",
        "SUM(CASE WHEN session_climbs.percent_finished = 100 THEN 1 ELSE 0 END) AS sent_climbs",
        "100.0 * SUM(CASE WHEN session_climbs.percent_finished = 100 THEN 1 ELSE 0 END) / COUNT(session_climbs.id) AS send_rate",
        "100.0 * SUM(CASE WHEN session_climbs.percent_finished <> 100 THEN 1 ELSE 0 END) / COUNT(session_climbs.id) AS fall_rate"
      )
      .where("(warmup = FALSE or warmup IS NULL) AND sessions.id = ?", @session.id)
      .group('tags.id')

    result.map do |stat|
      {
        tag: stat.tag,
        average_percent_complete: stat.average_percent_complete,
        average_number_of_attempts: stat.average_number_of_attempts,
        sent_climbs: stat.sent_climbs,
        send_rate: stat.send_rate,
        fall_rate: stat.fall_rate
      }
    end
  end
end
