class CreateDailyLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :daily_logs do |t|
      t.references :challenge, null: false, foreign_key: true
      t.integer :day_number,   null: false
      t.date    :logged_on,    null: false
      t.boolean :is_cheat_day, null: false, default: false

      # Tatooo式ダイエット 毎日の食事チェック10項目
      t.boolean :weighed_in,                null: false, default: false
      t.boolean :ate_breakfast,             null: false, default: false
      t.boolean :ate_two_veggies_each_meal, null: false, default: false
      t.boolean :ate_veggies_first,         null: false, default: false
      t.boolean :measured_rice,             null: false, default: false
      t.boolean :kept_rice_portion,         null: false, default: false
      t.boolean :avoided_sweet_drinks,      null: false, default: false
      t.boolean :ate_fermented_food,        null: false, default: false
      t.boolean :kept_snacks_under_100kcal, null: false, default: false
      t.boolean :ate_homemade_lunch,        null: false, default: false

      # 運動（任意・加点回復要素）
      t.boolean :exercised, null: false, default: false

      # 裏側の計算結果（画面上には項目ごとの点数を出さない）
      t.integer :penalty_points,     null: false, default: 0
      t.integer :recovery_points,    null: false, default: 0
      t.integer :anger_score_before, null: false, default: 0
      t.integer :anger_score_after,  null: false, default: 0

      t.timestamps
    end

    add_index :daily_logs, [:challenge_id, :day_number], unique: true
    add_index :daily_logs, [:challenge_id, :logged_on],  unique: true
  end
end