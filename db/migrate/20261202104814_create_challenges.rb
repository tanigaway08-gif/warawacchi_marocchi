class CreateChallenges < ActiveRecord::Migration[8.1]
  def change
    create_table :challenges do |t|
      t.string  :token,            null: false
      t.integer :partner,          null: false, default: 0
      t.integer :status,           null: false, default: 0
      t.integer :anger_score,      null: false, default: 0
      t.date    :started_on,       null: false
      t.integer :day_offset,       null: false, default: 0
      t.boolean :has_scale,        null: false, default: false
      t.integer :cheat_days_used,  null: false, default: 0

      # 毎日定時通知（任意）
      t.string  :reminder_email
      t.integer :reminder_hour
      t.boolean :reminder_enabled, null: false, default: false
      t.date    :last_reminded_on

      t.timestamps
    end

    add_index :challenges, :token, unique: true
    add_index :challenges, [:status, :reminder_enabled, :reminder_hour], name: "index_challenges_for_reminders"
  end
end