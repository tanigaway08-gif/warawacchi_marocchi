class DailyLog < ApplicationRecord
  belongs_to :challenge

  validates :day_number,
            presence: true,
            inclusion: { in: 1..TatoooDiet::Rules::TOTAL_DAYS },
            uniqueness: { scope: :challenge_id }
  validates :logged_on,
            presence: true,
            uniqueness: { scope: :challenge_id }

  # 画面表示用：その日に達成した食事項目数（10項目中）
  def achieved_count
    TatoooDiet::Rules.check_item_keys.count { |key| public_send(key) }
  end

  # 未達成項目を重要度（隠し減点）が高い順に最大limit件取得
  def prioritized_missed_items(limit: 2)
    TatoooDiet::Rules.missed_items_prioritized(self).first(limit)
  end

  # パートナーが喜ぶ条件（チートデイ以外で全達成、または運動・手作り弁当による回復あり）
  def delightful?
    (!is_cheat_day? && penalty_points.zero?) || exercised? || bonus_bento?
  end

  # ボーナス項目を1つでも達成したか（ビュー演出用）
  def any_bonus?
    exercised? || bonus_bento?
  end

  # 翁の表情判定（未達成があれば「喝！」の厳しめ顔）
  def okina_image_path
    if !is_cheat_day? && prioritized_missed_items(limit: 1).any?
      "pixel/okina_poodle_strict.png"
    else
      "pixel/okina_poodle_normal.png"
    end
  end
end