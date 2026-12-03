class DailyLogsController < ApplicationController
  before_action :set_challenge

  def create
    @daily_log = @challenge.record_daily_log!(daily_log_params)

    if @daily_log.nil?
      redirect_to challenge_path(@challenge), alert: @challenge.errors.full_messages.join(" / ")
      return
    end

    if @daily_log.errors.any?
      @today_log = @challenge.today_log
      @daily_logs_by_day = @challenge.daily_logs.index_by(&:day_number)
      flash.now[:alert] = @daily_log.errors.full_messages.join(" / ")
      render "challenges/show", status: :unprocessable_entity
      return
    end

    @challenge.reload
    @today_log = @daily_log
    @daily_logs_by_day = @challenge.daily_logs.index_by(&:day_number)
    @just_submitted = true

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to challenge_path(@challenge) }
    end
  end

  private

  def set_challenge
    @challenge = Challenge.find_by!(token: params[:challenge_token])
  end

  def daily_log_params
    params.require(:daily_log).permit(
      :is_cheat_day,
      :exercised,
      :bonus_bento,
      *TatoooDiet::Rules.check_item_keys
    )
  end
end