require "uri"

module TatoooDiet
  class CalendarExporter
    DEFAULT_HOUR = 20
    DURATION_MINUTES = 15

    def initialize(challenge, challenge_url:, hour: DEFAULT_HOUR)
      @challenge = challenge
      @challenge_url = challenge_url
      @hour = hour.to_i.clamp(0, 23)
    end

    # 予定の開始日（本日未報告なら今日から、本日報告済みなら明日から）
    def start_date
      @challenge.logged_today? ? (@challenge.effective_today + 1.day) : @challenge.effective_today
    end

    # 残り日数分の繰り返し回数（最大7回・最小1回）
    def repeat_count
      completed_or_passed = @challenge.logged_today? ? @challenge.current_day_number : (@challenge.current_day_number - 1)
      remaining = TatoooDiet::Rules::TOTAL_DAYS - completed_or_passed
      remaining.clamp(1, TatoooDiet::Rules::TOTAL_DAYS)
    end

    # ビュー側の data-calendar-reminder-title-value からも共通利用できるよう公開
    def event_title
      "【#{partner_name}】7日間習慣化修行 本日の報告"
    end

    # Googleカレンダー一括登録用URL
    def google_calendar_url
      jst = ActiveSupport::TimeZone["Asia/Tokyo"]
      start_time = jst.local(start_date.year, start_date.month, start_date.day, @hour, 0)
      end_time   = start_time + DURATION_MINUTES.minutes

      start_dt = start_time.utc.strftime("%Y%m%dT%H%M%SZ")
      end_dt   = end_time.utc.strftime("%Y%m%dT%H%M%SZ")

      query = URI.encode_www_form(
        action: "TEMPLATE",
        text: event_title,
        dates: "#{start_dt}/#{end_dt}",
        ctz: "Asia/Tokyo",
        recur: "RRULE:FREQ=DAILY;COUNT=#{repeat_count}",
        details: event_description
      )

      # calendar.google.com だとスマホアプリが直接開いて recur が無視されやすいため www.google.com を使用
      "https://www.google.com/calendar/render?#{query}"
    end

    # iPhone・Mac・Outlook等の標準カレンダー用 .ics データ（RFC 5545準拠）
    def to_ics
      now_utc  = Time.current.utc.strftime("%Y%m%dT%H%M%SZ")
      start_dt = format_local_datetime(start_date, @hour, 0)
      end_dt   = format_local_datetime(start_date, @hour, DURATION_MINUTES)

      lines = [
        "BEGIN:VCALENDAR",
        "VERSION:2.0",
        "PRODID:-//WarawacchiMarocchi//Diet7Days//JA",
        "CALSCALE:GREGORIAN",
        "METHOD:PUBLISH",
        "BEGIN:VTIMEZONE",
        "TZID:Asia/Tokyo",
        "BEGIN:STANDARD",
        "DTSTART:19700101T000000",
        "TZOFFSETFROM:+0900",
        "TZOFFSETTO:+0900",
        "TZNAME:JST",
        "END:STANDARD",
        "END:VTIMEZONE",
        "BEGIN:VEVENT",
        "UID:diet-7days-#{@challenge.token}-#{@hour}@warawacchi-marocchi",
        "DTSTAMP:#{now_utc}",
        "DTSTART;TZID=Asia/Tokyo:#{start_dt}",
        "DTEND;TZID=Asia/Tokyo:#{end_dt}",
        "RRULE:FREQ=DAILY;COUNT=#{repeat_count}",
        "SUMMARY:#{escape_ics_text(event_title)}",
        "DESCRIPTION:#{escape_ics_text(event_description)}",
        "URL:#{@challenge_url}",
        "BEGIN:VALARM",
        "ACTION:DISPLAY",
        "TRIGGER:-PT0M",
        "DESCRIPTION:#{escape_ics_text(alarm_message)}",
        "END:VALARM",
        "END:VEVENT",
        "END:VCALENDAR"
      ]

      # iCalendar規格では改行コードに CRLF (\r\n) が必須
      lines.join("\r\n") + "\r\n"
    end

    private

    def partner_name
      @challenge.partner_meta[:name]
    end

    def event_description
      speech =
        if @challenge.warawacchi?
          "1日でも報告を忘れるとわらわは都へ帰ってしまうぞ！今のうちに本日の活動を報告せよ！"
        else
          "1日でも報告を忘れるとまろは屋敷へ帰ってしまうでおじゃる！今のうちに本日の活動を報告するのじゃ！"
        end

      "#{speech}\n\n▼あなた専用の報告ページはこちら\n#{@challenge_url}"
    end

    def alarm_message
      "#{partner_name}が本日の報告を待っておるぞ！"
    end

    def format_local_datetime(date, hour, minute)
      format("%04d%02d%02dT%02d%02d00", date.year, date.month, date.day, hour, minute)
    end

    def escape_ics_text(text)
      text.to_s
          .gsub("\\", "\\\\\\\\")
          .gsub(";", "\\;")
          .gsub(",", "\\,")
          .gsub("\r\n", "\\n")
          .gsub("\n", "\\n")
    end
  end
end