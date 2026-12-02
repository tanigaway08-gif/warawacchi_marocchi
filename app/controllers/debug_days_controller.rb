class DebugDaysController < ApplicationController
  def create
    head :not_found and return unless Rails.env.development?

    challenge = Challenge.find_by!(token: params[:challenge_token])
    challenge.advance_debug_day!

    redirect_to challenge_path(challenge),
                notice: "【開発用】日付を1日進めました（現在：#{challenge.effective_today.strftime('%Y/%m/%d')}・#{challenge.current_day_number}日目）"
  end
end