class UpgradeTatoooDietRules < ActiveRecord::Migration[8.1]
  def change
    # 2つ目の準備タスク（体重計を毎朝目に入る場所に置く）
    add_column :challenges, :has_weight_scale_ready, :boolean, default: false, null: false

    # 新規開始時の怒りゲージ初期値を 10（半信半疑スタート）に変更
    change_column_default :challenges, :anger_score, from: 0, to: 10

    # ボーナス枠2つ目（昼ごはんを手作り弁当にした）
    add_column :daily_logs, :bonus_bento, :boolean, default: false, null: false
  end
end