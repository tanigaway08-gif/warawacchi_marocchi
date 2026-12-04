class AddBrushedTeethAfterMealsToDailyLogs < ActiveRecord::Migration[8.1]
  def change
    add_column :daily_logs, :brushed_teeth_after_meals, :boolean, default: false, null: false
  end
end