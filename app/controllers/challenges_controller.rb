class ChallengesController < ApplicationController
  before_action :set_challenge, only: %i[show complete_scale complete_weight_scale calendar wallpaper]

  def create
    partner = params[:partner].presence_in(Challenge.partners.keys) || "warawacchi"
    @challenge = Challenge.new(partner: partner)

    if @challenge.save
      store_challenge_cookie(@challenge.token)
      flash[:show_okite_modal] = true
      redirect_to challenge_path(@challenge), notice: "#{@challenge.partner_meta[:name]}との7日間の修行が始まりました！"
    else
      redirect_to root_path(new: 1), alert: "修行の開始に失敗しました。もう一度お試しください。"
    end
  end

  def show
    # アクセス時に前日までの未報告を検知し、未報告があれば即帰宅ステータスへ更新
    @challenge.check_missed_days!
    store_challenge_cookie(@challenge.token)

    @today_log = @challenge.today_log
    @daily_log = @today_log || @challenge.daily_logs.build
    @daily_logs_by_day = @challenge.daily_logs.index_by(&:day_number)
  end

  def complete_scale
    @anger_before = @challenge.anger_score
    @prep_updated = @challenge.complete_scale!
    @scale_speech = TatoooDiet::PartnerScripts.scale_completed_speech(@challenge.partner)

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to challenge_path(@challenge), notice: "「料理用の秤を用意して通常時のご飯の量を知る」を達成しました！" }
    end
  end

  def complete_weight_scale
    @anger_before = @challenge.anger_score
    @prep_updated = @challenge.complete_weight_scale_ready!
    @prep_speech =
      if @challenge.warawacchi?
        "ほう、体重計を出したか！毎朝乗る覚悟はできたようじゃな！"
      else
        "体重計を目に入る場所へ置いたでおじゃるか！本気度が見えて嬉しいでおじゃる！"
      end

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to challenge_path(@challenge), notice: "「体重計を目に入る場所に置く」を達成しました！" }
    end
  end

  # iPhone・Mac・標準カレンダー用の .ics ダウンロード
  def calendar
    hour = params[:hour].presence || TatoooDiet::CalendarExporter::DEFAULT_HOUR
    exporter = TatoooDiet::CalendarExporter.new(
      @challenge,
      challenge_url: challenge_url(@challenge),
      hour: hour
    )

    send_data exporter.to_ics,
              filename: "tatooo_diet_7days.ics",
              type: "text/calendar; charset=utf-8",
              disposition: "attachment"
  end

  # クリア特典：スマホ壁紙ダウンロード（7日間完走者のみ許可）
  def wallpaper
    unless @challenge.cleared?
      redirect_to challenge_path(@challenge), alert: "記念壁紙は7日間完走した方だけの特典です。"
      return
    end

    filename = @challenge.wallpaper_filename
    file_path = Rails.root.join("app/assets/images/wallpapers", filename)

    unless File.exist?(file_path)
      redirect_to challenge_path(@challenge), alert: "壁紙ファイルが見つかりませんでした。"
      return
    end

    send_file file_path,
              filename: @challenge.wallpaper_download_filename,
              type: "image/jpeg",
              disposition: "attachment"
  end

  private

  def set_challenge
    @challenge = Challenge.find_by!(token: params[:token])
  rescue ActiveRecord::RecordNotFound
    cookies.delete(:challenge_token)
    redirect_to root_path(new: 1), alert: "指定された修行ページが見つかりませんでした。新しく始めてください。"
  end

  def store_challenge_cookie(token)
    cookies.permanent.signed[:challenge_token] = {
      value: token,
      httponly: true,
      same_site: :lax
    }
  end
end