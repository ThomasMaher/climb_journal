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
      climbs_by_grade: climbs_by_grade,
      x_highest_sends_by_tag: top_x_for_tags
                                .order(sent_climbs: :desc)
                                .limit(highest_x)
                                .map(&send_stats)
                                .sort_by {|r| r[:tag]},
      x_highest_send_rate_by_tag: top_x_for_tags
                                .order(send_rate: :desc)
                                .limit(highest_x)
                                .map(&send_stats)
                                .sort_by {|r| r[:tag]},
      x_highest_fall_rate_by_tag: top_x_for_tags
                                .order(:fall_rate)
                                .limit(highest_x)
                                .map(&send_stats)
                                .sort_by {|r| r[:tag]},
      x_lowest_percent_by_tag: top_x_for_tags
                                .order(:average_percent_complete)
                                .limit(highest_x)
                                .map(&send_stats)
                                .sort_by {|r| r[:tag]}
    }
  end


  private

  def total_boulders
    @session.session_climbs.not_warmup.count
  end

  def highest_grade_sent
    @session.session_climbs.not_warmup.max_by(&:vgrade_range_max)&.vgrade_range_max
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
      .where("(warmup = FALSE or warmup IS NULL) AND sessions.id = ?", @session.id)
      .group('tags.id')
  end
end
