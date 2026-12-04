require "digest"

class Challenge < ApplicationRecord
  has_many :daily_logs, -> { order(:day_number) }, dependent: :destroy

  enum :partner, { warawacchi: 0, marocchi: 1 }
  enum :status,  { active: 0, cleared: 1, failed_anger: 2, failed_missed: 3 }

  # クリア特典スマホ壁紙（共通2種 + パートナー別4種 = 計6種からランダム抽選）
  COMMON_WALLPAPERS = [
    { key: "okina", file: "okina_wallpaper.jpg",           title: "師匠・翁トイプードル 特製見守り壁紙" },
    { key: "all",   file: "warawacchi_marocchi_okina.jpg", title: "わらわっち＆まろっち＆翁 全員集合壁紙" }
  ].freeze

  PARTNER_WALLPAPERS = {
    "warawacchi" => [
      { key: "warawacchi_1", file: "warawacchi_wallpaper.jpg",    title: "わらわっち 特製見守り壁紙（壱）" },
      { key: "warawacchi_2", file: "warawacchi_wallpapers_2.jpg", title: "わらわっち 特製見守り壁紙（弐）" },
      { key: "warawacchi_3", file: "warawacchi_wallpaper_3.jpg",  title: "わらわっち 特製見守り壁紙（参）" },
      { key: "warawacchi_4", file: "warawacchi_wallpaper_4.jpg",  title: "わらわっち 特製見守り壁紙（肆）" }
    ],
    "marocchi" => [
      { key: "marocchi_1", file: "marocchi_wallpaper.jpg",   title: "まろっち 特製見守り壁紙（壱）" },
      { key: "marocchi_2", file: "marocchi_wallpaper_2.jpg", title: "まろっち 特製見守り壁紙（弐）" },
      { key: "marocchi_3", file: "marocchi_wallpaper_3.jpg", title: "まろっち 特製見守り壁紙（参）" },
      { key: "marocchi_4", file: "marocchi_wallpaper_4.jpg", title: "まろっち 特製見守り壁紙（肆）" }
    ]
  }.freeze

  before_validation :assign_defaults, on: :create

  validates :token, presence: true, uniqueness: true
  validates :started_on, presence: true
  validates :anger_score, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: TatoooDiet::Rules::MAX_ANGER }
  validates :cheat_days_used, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: TatoooDiet::Rules::MAX_CHEAT_DAYS }

  validates :reminder_email,
            presence: true,
            format: { with: URI::MailTo::EMAIL_REGEXP },
            if: :reminder_enabled?
  validates :reminder_hour,
            presence: true,
            inclusion: { in: 0..23 },
            if: :reminder_enabled?

  # URLを /challenges/:token にするため、パラメータにtokenを使う
  def to_param
    token
  end

  # デバッグ用の日数オフセットを加味した「現在の日本時間の日付」
  def effective_today
    Time.zone.today + day_offset.days
  end

  # 挑戦開始日から数えた現在の日数（1日目〜）
  def current_day_number
    (effective_today - started_on).to_i + 1
  end

  # 画面表示用の日数（1〜7に丸める）
  def display_day_number
    current_day_number.clamp(1, TatoooDiet::Rules::TOTAL_DAYS)
  end

  def today_log
    daily_logs.find_by(day_number: current_day_number)
  end

  def logged_today?
    today_log.present?
  end

  def remaining_cheat_days
    [TatoooDiet::Rules::MAX_CHEAT_DAYS - cheat_days_used, 0].max
  end

  def can_use_cheat_day?
    remaining_cheat_days.positive?
  end

  def game_over?
    failed_anger? || failed_missed?
  end

  def all_prep_completed?
    has_scale? && has_weight_scale_ready?
  end

  # 未完了の初回準備タスク数（0〜2）
  def uncompleted_prep_count
    count = 0
    count += 1 unless has_scale?
    count += 1 unless has_weight_scale_ready?
    count
  end

  # 運動・弁当ボーナスで回復できる怒りゲージの下限値（未完了2個=>10 / 1個=>5 / 0個=>0）
  def anger_floor
    TatoooDiet::Rules.anger_floor(uncompleted_prep_count: uncompleted_prep_count)
  end

  def anger_level
    return :angry   if anger_score >= 65
    return :warning if anger_score >= 30

    :normal
  end

  # パートナーの表情ステート判定
  def partner_mood(latest_log: nil)
    return :clear   if cleared?
    return :angry   if anger_score >= 65
    return :warning if anger_score >= 30
    return :happy   if latest_log.present? && latest_log.delightful?

    :normal
  end

  def partner_image_path(latest_log: nil)
    "pixel/#{partner}_#{partner_mood(latest_log: latest_log)}.png"
  end

  # この挑戦の抽選候補（パートナー4種 + 翁1種 + 全員1種 = 6種）
  def wallpaper_candidates
    (PARTNER_WALLPAPERS[partner.to_s] || []) + COMMON_WALLPAPERS
  end

  # 挑戦ごとにランダムで1枚を決定（tokenベースなのでリロード・DL時も同じ1枚に固定）
  def selected_wallpaper
    candidates = wallpaper_candidates
    return COMMON_WALLPAPERS.first if candidates.empty?

    seed_source = token.presence || "#{id}-#{created_at&.to_i}"
    seed = Digest::SHA256.hexdigest("tatooo-wallpaper-#{seed_source}").to_i(16)
    candidates[seed % candidates.size]
  end

  # クリア特典スマホ壁紙のファイル名・アセットパス・表示タイトル
  def wallpaper_filename
    selected_wallpaper[:file]
  end

  def wallpaper_asset_path
    "wallpapers/#{wallpaper_filename}"
  end

  def wallpaper_title
    selected_wallpaper[:title]
  end

  def wallpaper_full_path
    Rails.root.join("app/assets/images", wallpaper_asset_path)
  end

  def wallpaper_download_filename
    "#{selected_wallpaper[:key]}_wallpaper.jpg"
  end

  def partner_meta
    TatoooDiet::PartnerScripts.meta(partner)
  end

  def today_okina_column
    TatoooDiet::OkinaColumns.for_day(display_day_number)
  end

  # 初回準備タスク①：料理用の秤を用意する（連打による二重回復を防止）
  def complete_scale!
    return false unless active?

    with_lock do
      return false if has_scale?

      next_anger = (anger_score - TatoooDiet::Rules::PREP_RECOVERY).clamp(0, TatoooDiet::Rules::MAX_ANGER)
      update!(has_scale: true, anger_score: next_anger)
    end
    true
  end

  # 初回準備タスク②：体重計を目に入る場所に置く（連打による二重回復を防止）
  def complete_weight_scale_ready!
    return false unless active?

    with_lock do
      return false if has_weight_scale_ready?

      next_anger = (anger_score - TatoooDiet::Rules::PREP_RECOVERY).clamp(0, TatoooDiet::Rules::MAX_ANGER)
      update!(has_weight_scale_ready: true, anger_score: next_anger)
    end
    true
  end

  # 前日までの未報告を検知したら即帰宅（ゲームオーバー）にする
  def check_missed_days!
    return false unless active?
    return false if current_day_number <= 1

    expected_previous_days = [current_day_number - 1, TatoooDiet::Rules::TOTAL_DAYS].min
    completed_previous_days = daily_logs.where(day_number: 1..expected_previous_days).count

    if completed_previous_days < expected_previous_days
      update!(status: :failed_missed)
      true
    else
      false
    end
  end

  # 毎日の報告を記録し、裏側で減点（初級3回目累積含む）・ボーナス回復・勝敗を確定する
  def record_daily_log!(log_params)
    check_missed_days!

    if !active?
      errors.add(:base, "この修行はすでに終了しています。")
      return nil
    end

    if logged_today?
      errors.add(:base, "本日の活動はすでに報告済みです。")
      return nil
    end

    if current_day_number > TatoooDiet::Rules::TOTAL_DAYS
      update!(status: :failed_missed)
      errors.add(:base, "報告期限を過ぎたため、パートナーは帰ってしまいました。")
      return nil
    end

    # build前に前日までの保存済みログを確定（初級3回目ペナルティの判定に使用）
    previous_logs = daily_logs.order(:day_number).to_a

    daily_log = daily_logs.build(log_params)
    daily_log.day_number = current_day_number
    daily_log.logged_on  = effective_today

    if daily_log.is_cheat_day? && !can_use_cheat_day?
      daily_log.errors.add(:is_cheat_day, "は7日間で2回までです。")
      return daily_log
    end

    penalty  = TatoooDiet::Rules.calculate_penalty(daily_log, previous_logs: previous_logs)
    recovery = TatoooDiet::Rules.calculate_recovery(daily_log)
    before   = anger_score
    after    = TatoooDiet::Rules.next_anger_score(
      current_anger: before,
      penalty: penalty,
      recovery: recovery,
      uncompleted_prep_count: uncompleted_prep_count
    )

    daily_log.penalty_points     = penalty
    daily_log.recovery_points    = recovery
    daily_log.anger_score_before = before
    daily_log.anger_score_after  = after

    transaction do
      daily_log.save!

      next_status =
        if after >= TatoooDiet::Rules::MAX_ANGER
          :failed_anger
        elsif current_day_number >= TatoooDiet::Rules::TOTAL_DAYS
          :cleared
        else
          :active
        end

      update!(
        anger_score: after,
        cheat_days_used: cheat_days_used + (daily_log.is_cheat_day? ? 1 : 0),
        status: next_status
      )
    end

    daily_log
  end

  # 開発環境限定：日付を1日進めて未報告チェックを実行
  def advance_debug_day!
    raise "Development environment only" unless Rails.env.development?

    increment!(:day_offset, 1)
    check_missed_days!
  end

  # リマインド対象かどうかの判定（互換性維持のため残置）
  def needs_reminder_today?(current_date = Time.zone.today)
    return false unless active? && reminder_enabled? && reminder_email.present?
    return false if last_reminded_on == current_date
    return false if logged_today?

    true
  end

  private

  def assign_defaults
    self.token       ||= generate_unique_token
    self.started_on  ||= Time.zone.today
    self.anger_score   = TatoooDiet::Rules::INITIAL_ANGER if anger_score.nil?
  end

  def generate_unique_token
    loop do
      candidate = SecureRandom.urlsafe_base64(24)
      break candidate unless self.class.exists?(token: candidate)
    end
  end
end