class AddAteProteinEachMealToDailyLogs < ActiveRecord::Migration[8.1]
  def change
    add_column :daily_logs, :ate_protein_each_meal, :boolean, default: false, null: false
  end
end